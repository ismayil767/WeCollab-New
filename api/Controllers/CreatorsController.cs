using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record InviteRequest(Guid CampaignId, string? Note);

[Route("api/creators")]
public class CreatorsController(AppDbContext db) : AppController(db)
{
    [HttpGet]
    public async Task<IActionResult> List([FromQuery] string? q, [FromQuery] int take = 30)
    {
        var query = Db.Creators.AsQueryable();
        if (!string.IsNullOrWhiteSpace(q)) query = query.Where(c => EF.Functions.ILike(c.Name, $"%{q}%") || EF.Functions.ILike(c.Handle, $"%{q}%"));
        var list = await query.OrderByDescending(c => c.Followers).Take(Math.Clamp(take, 1, 100)).ToListAsync();
        return Ok(list.Select(BookingsController.CreatorDto));
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> Get(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Creators.FindAsync(id);
        if (c == null) return NotFound();
        var content = await Db.ContentItems.Where(x => x.Booking.CreatorId == id && x.Approved).OrderByDescending(x => x.PostedAt).Take(24).ToListAsync();
        var history = await Db.Bookings.Include(x => x.Campaign).Include(x => x.Content)
            .Where(x => x.CreatorId == id && (x.Status == BookingStatus.Completed || x.Status == BookingStatus.InProgress || x.Status == BookingStatus.Upcoming || x.Status == BookingStatus.Archived || x.Status == BookingStatus.Cancelled))
            .OrderByDescending(x => x.VisitAt ?? x.AppliedAt).ToListAsync();
        object H(Booking y) => new
        {
            y.Id, campaign = y.Campaign.Name, y.VisitAt, status = y.Status.ToString(),
            content = string.Join(", ", y.Content.GroupBy(x => x.Type).Select(g => $"{g.Count()} {g.Key}{(g.Count() > 1 ? "s" : "")}")),
        };
        return Ok(new
        {
            creator = BookingsController.CreatorDto(c),
            content = content.Select(BookingsController.ContentDto),
            collabsWithYou = history.Where(y => y.Campaign.BusinessId == b.Id).Select(H),
            otherCollabs = history.Where(y => y.Campaign.BusinessId != b.Id).Select(H),
            blocked = await Db.BlockedCreators.AnyAsync(x => x.BusinessId == b.Id && x.CreatorId == id),
        });
    }

    /// <summary>Updates followers, engagement rate and average views from the creator's public Instagram account.</summary>
    [HttpPost("{id:guid}/instagram/refresh")]
    public async Task<IActionResult> RefreshInstagram(Guid id, [FromServices] InstagramInsightsService insights, CancellationToken ct)
    {
        var c = await Db.Creators.FindAsync([id], ct);
        if (c == null) return NotFound();
        if (string.IsNullOrWhiteSpace(c.Instagram)) return BadRequest(new { message = "This creator has no Instagram username" });
        try
        {
            var stats = await insights.GetAsync(c.Instagram, ct);
            c.Followers = stats.Followers;
            if (stats.EngagementRate is { } rate) c.EngagementRate = rate;
            if (stats.AvgViews is { } views) c.AvgViews = views;
            await Db.SaveChangesAsync(ct);
            return Ok(new { creator = BookingsController.CreatorDto(c), stats });
        }
        catch (InstagramInsightsException e) { return BadRequest(new { message = e.Message }); }
    }

    /// <summary>Campaigns the creator can be invited to, with remaining spots.</summary>
    [HttpGet("{id:guid}/invite-options")]
    public async Task<IActionResult> InviteOptions(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var campaigns = await Db.Campaigns.Where(c => c.BusinessId == b.Id && (c.Status == CampaignStatus.Active || c.Status == CampaignStatus.Scheduled))
            .Select(c => new
            {
                c.Id, c.Name, c.EndDate, c.ConfigJson, c.CreatorsNeeded,
                taken = c.Bookings.Count(x => x.Status == BookingStatus.Upcoming || x.Status == BookingStatus.InProgress || x.Status == BookingStatus.Completed),
                alreadyInvited = c.Bookings.Any(x => x.CreatorId == id && x.Status == BookingStatus.Applied),
            }).ToListAsync();
        var locations = await Db.Locations.Where(l => l.BusinessId == b.Id).ToListAsync();
        return Ok(campaigns.Select(c =>
        {
            var cfg = ParseJson(c.ConfigJson);
            string? loc = null;
            if (cfg.TryGetProperty("locationIds", out var ids) && ids.ValueKind == System.Text.Json.JsonValueKind.Array && ids.GetArrayLength() > 0)
                loc = locations.FirstOrDefault(l => l.Id.ToString() == ids[0].GetString())?.Name;
            loc ??= locations.FirstOrDefault(l => l.IsPrimary)?.Name;
            return new { c.Id, c.Name, c.EndDate, location = loc, spotsLeft = Math.Max(0, c.CreatorsNeeded - c.taken), c.alreadyInvited };
        }));
    }

    [HttpPost("{id:guid}/invite")]
    public async Task<IActionResult> Invite(Guid id, InviteRequest req)
    {
        var b = await CurrentBusinessAsync();
        var creator = await Db.Creators.FindAsync(id);
        var campaign = await Db.Campaigns.Include(c => c.Bookings).FirstOrDefaultAsync(c => c.Id == req.CampaignId && c.BusinessId == b.Id);
        if (creator == null || campaign == null) return NotFound();
        if (campaign.Status is not (CampaignStatus.Active or CampaignStatus.Scheduled)) return BadRequest(new { message = "Only live campaigns accept invites" });
        var taken = campaign.Bookings.Count(x => x.Status is BookingStatus.Upcoming or BookingStatus.InProgress or BookingStatus.Completed);
        if (taken >= campaign.CreatorsNeeded) return BadRequest(new { message = "This campaign is full" });
        if (campaign.Bookings.Any(x => x.CreatorId == id && x.Status == BookingStatus.Applied)) return Conflict(new { message = "Already invited" });

        var booking = new Booking
        {
            CampaignId = campaign.Id, CreatorId = id, Invited = true, InviteNote = req.Note,
            ExpiresAt = DateTime.UtcNow.AddDays(6),
            LocationId = (await Db.Locations.FirstOrDefaultAsync(l => l.BusinessId == b.Id && l.IsPrimary))?.Id,
        };
        Db.Bookings.Add(booking);
        Db.BookingEvents.Add(new BookingEvent { BookingId = booking.Id, Kind = "invited", Title = $"Invited to {campaign.Name}", Subtitle = req.Note });
        await Db.SaveChangesAsync();
        return Ok(new { booking.Id });
    }
}

[Route("api/content")]
public class ContentController(AppDbContext db) : AppController(db)
{
    [HttpGet]
    public async Task<IActionResult> List([FromQuery] Guid? campaignId, [FromQuery] string? type, [FromQuery] int? days)
    {
        var b = await CurrentBusinessAsync();
        var q = Db.ContentItems.Include(x => x.Booking).ThenInclude(x => x.Creator).Include(x => x.Booking).ThenInclude(x => x.Campaign)
            .Where(x => x.Booking.Campaign.BusinessId == b.Id && x.Approved);
        if (campaignId != null) q = q.Where(x => x.Booking.CampaignId == campaignId);
        if (Enum.TryParse<ContentType>(type, true, out var t)) q = q.Where(x => x.Type == t);
        if (days is > 0) q = q.Where(x => x.PostedAt >= DateTime.UtcNow.AddDays(-days.Value));
        var list = await q.OrderByDescending(x => x.PostedAt).ToListAsync();
        return Ok(list.Select(Dto));
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> Get(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var x = await Db.ContentItems.Include(c => c.Booking).ThenInclude(c => c.Creator).Include(c => c.Booking).ThenInclude(c => c.Campaign)
            .FirstOrDefaultAsync(c => c.Id == id && c.Booking.Campaign.BusinessId == b.Id);
        return x == null ? NotFound() : Ok(Dto(x));
    }

    private static object Dto(ContentItem x) => new
    {
        item = BookingsController.ContentDto(x),
        creator = new { x.Booking.Creator.Id, x.Booking.Creator.Name, x.Booking.Creator.Handle, x.Booking.Creator.AvatarUrl },
        campaign = new { x.Booking.Campaign.Id, x.Booking.Campaign.Name },
        visitDate = x.Booking.VisitedAt ?? x.Booking.VisitAt,
    };
}

[Route("api/reports")]
public class ReportsController(AppDbContext db) : AppController(db)
{
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] int days = 30, [FromQuery] Guid? campaignId = null)
    {
        days = Math.Clamp(days, 1, 3650);
        var b = await CurrentBusinessAsync();
        var now = DateTime.UtcNow;
        var from = now.AddDays(-days);
        var prevFrom = from.AddDays(-days);

        var baseQ = Db.ContentItems.Include(x => x.Booking).ThenInclude(x => x.Creator).Include(x => x.Booking).ThenInclude(x => x.Campaign)
            .Where(x => x.Booking.Campaign.BusinessId == b.Id);
        if (campaignId != null) baseQ = baseQ.Where(x => x.Booking.CampaignId == campaignId);
        var cur = await baseQ.Where(x => x.PostedAt >= from).ToListAsync();
        var prev = await baseQ.Where(x => x.PostedAt >= prevFrom && x.PostedAt < from).ToListAsync();

        static double Eng(IEnumerable<ContentItem> xs, Platform? p = null)
        {
            var l = xs.Where(x => p == null || x.Platform == p).ToList();
            var v = l.Sum(x => x.Views);
            return v == 0 ? 0 : Math.Round(l.Sum(x => x.Likes + x.Comments + x.Saves + x.Shares) * 100.0 / v, 1);
        }
        static double Delta(double a, double b) => b == 0 ? (a > 0 ? 100 : 0) : Math.Round((a - b) * 100 / b);

        var reach = cur.Sum(x => x.Reach);
        var views = cur.Sum(x => x.Views);
        var saves = cur.Sum(x => x.Saves);
        var shares = cur.Sum(x => x.Shares);
        var likes = cur.Sum(x => x.Likes);
        var comments = cur.Sum(x => x.Comments);
        var interactions = likes + shares + saves + comments;
        var prevInteractions = prev.Sum(x => x.Likes + x.Shares + x.Saves + x.Comments);

        // Cumulative views series bucketed into ~12 points.
        var buckets = 12;
        var step = TimeSpan.FromTicks((now - from).Ticks / buckets);
        var series = Enumerable.Range(1, buckets).Select(i =>
        {
            var end = from + step * i;
            var upTo = cur.Where(x => x.PostedAt <= end).ToList();
            return new { date = end, views = upTo.Sum(x => x.Views), engagement = upTo.Sum(x => x.Likes + x.Comments + x.Saves + x.Shares) };
        });

        var topCampaigns = cur.GroupBy(x => x.Booking.Campaign)
            .Select(g => new { id = g.Key.Id, name = g.Key.Name, content = g.Count(), reach = g.Sum(x => x.Reach), views = g.Sum(x => x.Views), engagement = g.Sum(x => x.Likes + x.Comments + x.Saves + x.Shares) })
            .OrderByDescending(x => x.reach).Take(5);
        var topContent = cur.OrderByDescending(x => x.Views).Take(5).Select(x => new
        {
            x.Id, creator = x.Booking.Creator.Name, type = x.Type.ToString(), x.ThumbnailUrl, x.Views, x.Likes, x.Comments, x.Saves, x.Shares,
        });
        var topLocation = await Db.Bookings.Where(x => x.Campaign.BusinessId == b.Id && x.Location != null && x.Status == BookingStatus.Completed)
            .GroupBy(x => x.Location!.Name).OrderByDescending(g => g.Count()).Select(g => g.Key).FirstOrDefaultAsync();

        string K(int n) => n >= 1000 ? $"{n / 1000.0:0.#}k" : n.ToString();
        return Ok(new
        {
            kpis = new
            {
                reach = new { value = reach, delta = Delta(reach, prev.Sum(x => x.Reach)), note = topLocation != null ? $"≈ {topLocation}" : "Across all creators" },
                views = new { value = views, delta = Delta(views, prev.Sum(x => x.Views)), note = $"IG {K(cur.Where(x => x.Platform == Platform.Instagram).Sum(x => x.Views))} · TikTok {K(cur.Where(x => x.Platform == Platform.TikTok).Sum(x => x.Views))}" },
                engagementRate = new { value = Eng(cur), delta = Math.Round(Eng(cur) - Eng(prev), 1), note = $"IG {Eng(cur, Platform.Instagram)}% · TikTok {Eng(cur, Platform.TikTok)}%" },
                visitIntent = new { value = saves + shares, delta = Delta(saves + shares, prev.Sum(x => x.Saves + x.Shares)), note = $"{K(saves)} saves · {K(shares)} shares" },
            },
            series,
            engagement = new
            {
                total = interactions,
                delta = Delta(interactions, prevInteractions),
                likes, shares, saves, comments,
            },
            topCampaigns,
            topContent,
        });
    }
}

[Route("api/search")]
public class SearchController(AppDbContext db) : AppController(db)
{
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string q)
    {
        var b = await CurrentBusinessAsync();
        if (string.IsNullOrWhiteSpace(q)) return Ok(new { campaigns = Array.Empty<object>(), creators = Array.Empty<object>() });
        var like = $"%{q}%";
        var campaigns = await Db.Campaigns.Where(c => c.BusinessId == b.Id && (EF.Functions.ILike(c.Name, like) || EF.Functions.ILike(c.OfferSummary ?? "", like)))
            .Take(5).Select(c => new { c.Id, c.Name, status = c.Status.ToString(), c.OfferSummary }).ToListAsync();
        var bookings = await Db.Bookings.Where(x => x.Campaign.BusinessId == b.Id && (EF.Functions.ILike(x.Creator.Name, like) || EF.Functions.ILike(x.Creator.Handle, like)))
            .OrderByDescending(x => x.AppliedAt).Take(5)
            .Select(x => new { x.Id, creator = x.Creator.Name, x.Creator.Handle, campaign = x.Campaign.Name, status = x.Status.ToString() }).ToListAsync();
        return Ok(new { campaigns, bookings });
    }
}
