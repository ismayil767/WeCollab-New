using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Controllers;

public record AcceptRequest(DateTime? VisitAt, Guid? LocationId, string? Note);
public record ConfirmRequest(DateTime? VisitAt);
public record RateRequest(int Rating, string? Feedback);
public record DeclineRequest(string Reason, string? Note, bool Block);
public record ProposeRequest(List<DateTime> Slots, string? Note);
public record RescheduleRequest(DateTime VisitAt);
public record CancelRequest(string? Reason);
public record CompleteRequest(int Rating, string? Feedback, bool Block);
public record ReportRequest(string Reason, string? Note);

[Route("api/bookings")]
public class BookingsController(AppDbContext db) : AppController(db)
{
    private static readonly Dictionary<string, BookingStatus[]> Tabs = new()
    {
        ["applications"] = [BookingStatus.Applied],
        ["upcoming"] = [BookingStatus.Upcoming],
        ["inprogress"] = [BookingStatus.InProgress],
        ["completed"] = [BookingStatus.Completed],
        ["archived"] = [BookingStatus.Archived, BookingStatus.Declined, BookingStatus.Cancelled, BookingStatus.Expired, BookingStatus.NoShow],
    };

    public static object CreatorDto(Creator c) => new
    {
        c.Id, c.Name, c.Handle, c.AvatarUrl, c.Bio, c.City, c.Verified, c.Followers, c.Reach30d, c.AvgViews,
        c.EngagementRate, c.Instagram, c.TikTok, c.Categories, c.MenPercent,
        age = ParseJson(c.AgeJson), location = ParseJson(c.LocationJson),
        c.CollabsCompleted, c.CollabsCancelled, c.NoShows, c.Rating,
    };

    public static object ContentDto(ContentItem x) => new
    {
        x.Id, x.BookingId, type = x.Type.ToString(), platform = x.Platform.ToString(), x.Url, x.ThumbnailUrl, x.MediaUrl,
        x.Views, x.Reach, x.Likes, x.Comments, x.Saves, x.Shares, x.AvgWatchSeconds, x.PostedAt,
        engagementRate = x.Views == 0 ? 0 : Math.Round((x.Likes + x.Comments + x.Saves + x.Shares) * 100.0 / x.Views, 1),
    };

    private static object Summary(Booking x) => new
    {
        x.Id, status = x.Status.ToString(), x.AppliedAt, x.ExpiresAt, x.VisitAt, x.Guests, x.CompletedAt, x.ContentDueAt,
        x.NeedsConfirmation, x.Rating, x.CreatorFeedback, x.DeclineReason, x.CancelledBy, x.CancelReason, x.ClosedAt, x.Invited, x.ReportReason,
        creator = new { x.Creator.Id, x.Creator.Name, x.Creator.Handle, x.Creator.AvatarUrl, x.Creator.Followers },
        campaign = new { x.Campaign.Id, x.Campaign.Name, x.Campaign.OfferSummary, type = x.Campaign.Type.ToString() },
        location = x.Location == null ? null : new { x.Location.Id, x.Location.Name, x.Location.Address },
        deliverablesDone = x.Content.Count,
        deliverablesTotal = DeliverableCount(x.Campaign.ConfigJson),
    };

    private static int DeliverableCount(string configJson)
    {
        var cfg = ParseJson(configJson);
        if (!cfg.TryGetProperty("deliverables", out var d) || d.ValueKind != JsonValueKind.Array) return 0;
        return d.EnumerateArray().Sum(e => e.TryGetProperty("count", out var n) && n.TryGetInt32(out var i) ? i : 1);
    }

    private IQueryable<Booking> Scoped(Guid businessId) => Db.Bookings
        .Include(x => x.Creator).Include(x => x.Campaign).Include(x => x.Location).Include(x => x.Content)
        .Where(x => x.Campaign.BusinessId == businessId);

    private async Task ExpireAsync(Guid businessId) =>
        await Db.Bookings.Where(x => x.Campaign.BusinessId == businessId && x.Status == BookingStatus.Applied && x.ExpiresAt < DateTime.UtcNow)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.Status, BookingStatus.Expired).SetProperty(x => x.ClosedAt, x => x.ExpiresAt));

    [HttpGet]
    public async Task<IActionResult> List([FromQuery] string tab = "applications", [FromQuery] string sort = "expiring", [FromQuery] Guid? campaignId = null, [FromQuery] string? q = null)
    {
        var b = await CurrentBusinessAsync();
        await ExpireAsync(b.Id);
        var statuses = Tabs.GetValueOrDefault(tab.ToLowerInvariant()) ?? Tabs["applications"];
        var query = Scoped(b.Id).Where(x => statuses.Contains(x.Status));
        if (campaignId != null) query = query.Where(x => x.CampaignId == campaignId);
        if (!string.IsNullOrWhiteSpace(q)) query = query.Where(x => EF.Functions.ILike(x.Creator.Name, $"%{q}%") || EF.Functions.ILike(x.Creator.Handle, $"%{q}%"));
        query = sort switch
        {
            "newest" => query.OrderByDescending(x => x.AppliedAt),
            "followers" => query.OrderByDescending(x => x.Creator.Followers),
            "visit" => query.OrderBy(x => x.VisitAt),
            _ => tab == "applications" ? query.OrderBy(x => x.ExpiresAt) : query.OrderBy(x => x.VisitAt ?? x.AppliedAt),
        };
        var items = await query.ToListAsync();

        var all = await Db.Bookings.Where(x => x.Campaign.BusinessId == b.Id).GroupBy(x => x.Status).Select(g => new { g.Key, n = g.Count() }).ToListAsync();
        var counts = Tabs.ToDictionary(t => t.Key, t => all.Where(a => t.Value.Contains(a.Key)).Sum(a => a.n));
        return Ok(new { items = items.Select(Summary), counts });
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> Get(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var x = await Scoped(b.Id).Include(y => y.Events).FirstOrDefaultAsync(y => y.Id == id);
        if (x == null) return NotFound();

        var history = await Db.Bookings.Include(y => y.Campaign).Include(y => y.Content)
            .Where(y => y.CreatorId == x.CreatorId && y.Id != x.Id && y.Status != BookingStatus.Applied && y.Status != BookingStatus.Declined && y.Status != BookingStatus.Expired)
            .OrderByDescending(y => y.VisitAt ?? y.AppliedAt).ToListAsync();
        object H(Booking y) => new
        {
            y.Id, campaign = y.Campaign.Name, y.VisitAt, status = y.Status.ToString(),
            content = string.Join(", ", y.Content.GroupBy(c => c.Type).Select(g => $"{g.Count()} {g.Key}{(g.Count() > 1 ? "s" : "")}")),
        };
        var blocked = await Db.BlockedCreators.AnyAsync(bc => bc.BusinessId == b.Id && bc.CreatorId == x.CreatorId);

        return Ok(new
        {
            x.Id, status = x.Status.ToString(), x.Message, x.AppliedAt, x.ExpiresAt, x.VisitAt, x.Guests,
            suggestedSlots = ParseJson(x.SuggestedSlotsJson), proposedSlots = ParseJson(x.ProposedSlotsJson), x.ProposalNote,
            x.DeclineReason, x.DeclineNote, x.NeedsConfirmation, x.AcceptNote, x.CancelledBy, x.CancelReason, x.ClosedAt, x.AcceptedAt, x.VisitedAt, x.CompletedAt, x.ContentDueAt,
            x.Rating, x.Feedback, x.FeedbackBy, x.FeedbackAt,
            creatorFeedbackTags = ParseJson(x.CreatorFeedbackTagsJson), x.CreatorFeedback, x.CreatorFeedbackAt,
            x.ReportReason, x.ReportNote, x.Invited, x.InviteNote, blocked,
            creator = CreatorDto(x.Creator),
            campaign = CampaignsController.Dto(x.Campaign),
            location = x.Location == null ? null : new { x.Location.Id, x.Location.Name, x.Location.Address, x.Location.City },
            events = x.Events.OrderBy(e => e.At).Select(e => new { e.Id, e.Kind, e.Title, e.Subtitle, e.At }),
            content = x.Content.OrderBy(c => c.PostedAt).Select(ContentDto),
            deliverablesTotal = DeliverableCount(x.Campaign.ConfigJson),
            collabsWithYou = history.Where(y => y.Campaign.BusinessId == b.Id).Select(H),
            otherCollabs = history.Where(y => y.Campaign.BusinessId != b.Id).Select(H),
        });
    }

    /// <summary>Upcoming visits, used by the "Other visits" panel when proposing dates.</summary>
    [HttpGet("visits")]
    public async Task<IActionResult> Visits([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        var b = await CurrentBusinessAsync();
        from = DateTime.SpecifyKind(from, DateTimeKind.Utc);
        to = DateTime.SpecifyKind(to, DateTimeKind.Utc);
        var list = await Scoped(b.Id).Where(x => x.Status == BookingStatus.Upcoming && x.VisitAt >= from && x.VisitAt <= to)
            .OrderBy(x => x.VisitAt).ToListAsync();
        return Ok(list.Select(Summary));
    }

    private async Task<(Business, Booking?)> Load(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var x = await Scoped(b.Id).FirstOrDefaultAsync(y => y.Id == id);
        return (b, x);
    }

    private void Event(Booking x, string kind, string title, string? subtitle = null) =>
        Db.BookingEvents.Add(new BookingEvent { BookingId = x.Id, Kind = kind, Title = title, Subtitle = subtitle });

    private IActionResult Invalid(string msg) => BadRequest(new { message = msg });

    private static readonly TimeZoneInfo Baku = FindBaku();
    private static TimeZoneInfo FindBaku()
    {
        try { return TimeZoneInfo.FindSystemTimeZoneById("Asia/Baku"); }
        catch { return TimeZoneInfo.CreateCustomTimeZone("Asia/Baku", TimeSpan.FromHours(4), "Baku", "Baku"); }
    }

    /// <summary>Visit times are stored in UTC; timeline text is read by venues in Baku.</summary>
    private static DateTime Local(DateTime utc) => TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(utc, DateTimeKind.Utc), Baku);

    /// <summary>True when the campaign already has as many booked creators as it asked for.</summary>
    private async Task<bool> IsFullAsync(Booking x)
    {
        var needed = await Db.Campaigns.Where(c => c.Id == x.CampaignId).Select(c => c.CreatorsNeeded).FirstAsync();
        var taken = await Db.Bookings.CountAsync(y => y.CampaignId == x.CampaignId && y.Id != x.Id &&
            (y.Status == BookingStatus.Upcoming || y.Status == BookingStatus.InProgress || y.Status == BookingStatus.Completed));
        return needed > 0 && taken >= needed;
    }

    private async Task Block(Guid businessId, Guid creatorId)
    {
        if (!await Db.BlockedCreators.AnyAsync(bc => bc.BusinessId == businessId && bc.CreatorId == creatorId))
            Db.BlockedCreators.Add(new BlockedCreator { BusinessId = businessId, CreatorId = creatorId });
    }

    [HttpPost("{id:guid}/accept")]
    public async Task<IActionResult> Accept(Guid id, AcceptRequest req)
    {
        var (b, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status != BookingStatus.Applied) return Invalid("Only pending applications can be accepted");
        if (req.LocationId != null && !await Db.Locations.AnyAsync(l => l.Id == req.LocationId && l.BusinessId == b.Id))
            return Invalid("Pick one of your locations");
        if (await IsFullAsync(x)) return Invalid("This campaign is full");
        var visit = req.VisitAt ?? FromJson<List<DateTime>>(x.SuggestedSlotsJson)?.FirstOrDefault();
        if (visit == null || visit == default(DateTime)) return Invalid("Pick a visit date");
        x.VisitAt = DateTime.SpecifyKind(visit.Value, DateTimeKind.Utc);
        if (req.LocationId != null) x.LocationId = req.LocationId;
        x.Status = BookingStatus.Upcoming;
        x.AcceptedAt = DateTime.UtcNow;
        x.AcceptNote = req.Note;
        x.NeedsConfirmation = false;
        Event(x, "booked", "Visit booked", $"For {Local(x.VisitAt!.Value):dddd d MMM, HH:mm}");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/propose")]
    public async Task<IActionResult> Propose(Guid id, ProposeRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status is not (BookingStatus.Applied or BookingStatus.Upcoming)) return Invalid("Dates can't be changed for this booking");
        if (x.Status == BookingStatus.Applied && await IsFullAsync(x)) return Invalid("This campaign is full");
        if (req.Slots.Count is 0 or > 2) return Invalid("Select one or two dates");
        var slots = req.Slots.Select(s => DateTime.SpecifyKind(s, DateTimeKind.Utc)).OrderBy(s => s).ToList();
        x.ProposedSlotsJson = ToJson(slots);
        x.ProposalNote = req.Note;
        x.VisitAt = slots[0];
        if (x.Status == BookingStatus.Applied) { x.Status = BookingStatus.Upcoming; x.AcceptedAt = DateTime.UtcNow; }
        Event(x, "proposed", "New dates proposed", string.Join(" or ", slots.Select(s => Local(s).ToString("ddd d MMM, HH:mm"))));
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/decline")]
    public async Task<IActionResult> Decline(Guid id, DeclineRequest req)
    {
        var (b, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status != BookingStatus.Applied) return Invalid("Only pending applications can be declined");
        x.Status = BookingStatus.Declined;
        x.ClosedAt = DateTime.UtcNow;
        x.DeclineReason = req.Reason;
        x.DeclineNote = req.Note;
        if (req.Block) await Block(b.Id, x.CreatorId);
        Event(x, "declined", "Application declined", req.Reason);
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/reschedule")]
    public async Task<IActionResult> Reschedule(Guid id, RescheduleRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status != BookingStatus.Upcoming) return Invalid("Only upcoming visits can be rescheduled");
        x.VisitAt = DateTime.SpecifyKind(req.VisitAt, DateTimeKind.Utc);
        Event(x, "rescheduled", "Visit rescheduled", $"{Local(x.VisitAt!.Value):ddd d MMM, HH:mm}");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/confirm")]
    public async Task<IActionResult> Confirm(Guid id, ConfirmRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status != BookingStatus.Upcoming) return Invalid("Only upcoming visits can be confirmed");
        if (req.VisitAt != null) x.VisitAt = DateTime.SpecifyKind(req.VisitAt.Value, DateTimeKind.Utc);
        x.NeedsConfirmation = false;
        var user = await Db.Users.FindAsync(UserId);
        Event(x, "confirmed", "Visit confirmed", $"Confirmed by {user?.FirstName}");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/rate")]
    public async Task<IActionResult> Rate(Guid id, RateRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status is not (BookingStatus.Completed or BookingStatus.Archived)) return Invalid("Only completed collabs can be rated");
        if (req.Rating is < 1 or > 5) return Invalid("Rate the collab from 1 to 5 stars");
        var user = await Db.Users.FindAsync(UserId);
        x.Rating = req.Rating;
        x.Feedback = req.Feedback;
        x.FeedbackBy = user?.FirstName;
        x.FeedbackAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/checkin")]
    public async Task<IActionResult> CheckIn(Guid id)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status != BookingStatus.Upcoming) return Invalid("Only upcoming visits can be checked in");
        x.Status = BookingStatus.InProgress;
        x.NeedsConfirmation = false;
        x.VisitedAt = DateTime.UtcNow;
        x.ContentDueAt = DateTime.UtcNow.AddDays(7);
        var u = await Db.Users.FindAsync(UserId);
        Event(x, "arrived", "Arrival confirmed", $"Confirmed by {u?.FirstName}");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/cancel")]
    public async Task<IActionResult> Cancel(Guid id, CancelRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status is not (BookingStatus.Upcoming or BookingStatus.InProgress)) return Invalid("This booking can't be cancelled");
        x.Status = BookingStatus.Cancelled;
        x.CancelledBy = "venue";
        x.CancelReason = req.Reason;
        x.ClosedAt = DateTime.UtcNow;
        x.NeedsConfirmation = false;
        Event(x, "cancelled", "Booking cancelled", req.Reason);
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/complete")]
    public async Task<IActionResult> Complete(Guid id, CompleteRequest req)
    {
        var (b, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status is not (BookingStatus.InProgress or BookingStatus.Upcoming)) return Invalid("Only active collabs can be completed");
        if (req.Rating is < 1 or > 5) return Invalid("Rate the collab from 1 to 5 stars");
        var user = await Db.Users.FindAsync(UserId);
        x.Status = BookingStatus.Completed;
        x.CompletedAt = DateTime.UtcNow;
        x.VisitedAt ??= x.VisitAt;
        x.Rating = req.Rating;
        x.Feedback = req.Feedback;
        x.FeedbackBy = user?.FirstName;
        x.FeedbackAt = DateTime.UtcNow;
        if (req.Block) await Block(b.Id, x.CreatorId);
        x.Creator.CollabsCompleted++;
        Event(x, "completed", "Collab completed", $"{x.Content.Count} of {DeliverableCount(x.Campaign.ConfigJson)} delivered");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/report")]
    public async Task<IActionResult> Report(Guid id, ReportRequest req)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        x.ReportReason = req.Reason;
        x.ReportNote = req.Note;
        if (req.Reason.Contains("show", StringComparison.OrdinalIgnoreCase) && x.Status is BookingStatus.Upcoming or BookingStatus.InProgress)
        {
            x.Status = BookingStatus.NoShow;
            x.ClosedAt = DateTime.UtcNow;
            x.Creator.NoShows++;
        }
        Event(x, "reported", "Issue reported", req.Reason);
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/archive")]
    public async Task<IActionResult> Archive(Guid id)
    {
        var (_, x) = await Load(id);
        if (x == null) return NotFound();
        if (x.Status is BookingStatus.Applied or BookingStatus.Upcoming or BookingStatus.InProgress) return Invalid("Finish or cancel this booking before archiving it");
        x.Status = BookingStatus.Archived;
        Event(x, "archived", "Archived");
        await Db.SaveChangesAsync();
        return Ok(new { x.Id, status = x.Status.ToString() });
    }

    [HttpPost("{id:guid}/unblock")]
    public async Task<IActionResult> Unblock(Guid id)
    {
        var (b, x) = await Load(id);
        if (x == null) return NotFound();
        await Db.BlockedCreators.Where(bc => bc.BusinessId == b.Id && bc.CreatorId == x.CreatorId).ExecuteDeleteAsync();
        return NoContent();
    }
}
