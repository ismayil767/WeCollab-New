using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Controllers;

public record CampaignRequest(
    string? Name, string? Details, string? Type, string? OfferSummary, int? CreatorsNeeded,
    DateTime? StartDate, DateTime? EndDate, DateTime? ApplicationDeadline, string? CoverUrl,
    JsonElement? Config);

[Route("api/campaigns")]
public class CampaignsController(AppDbContext db) : AppController(db)
{
    public static object Dto(Campaign c, int applications = 0, int accepted = 0) => new
    {
        c.Id, c.Name, c.Details, status = c.Status.ToString(), type = c.Type.ToString(), c.OfferSummary,
        c.CreatorsNeeded, c.StartDate, c.EndDate, c.ApplicationDeadline, c.CoverUrl,
        config = ParseJson(c.ConfigJson), c.CreatedAt, c.UpdatedAt, c.PublishedAt,
        applications, accepted,
    };

    /// <summary>Promotes scheduled campaigns whose start date has arrived and completes expired ones.</summary>
    private async Task RefreshStatusesAsync(Guid businessId)
    {
        var now = DateTime.UtcNow;
        await Db.Campaigns.Where(c => c.BusinessId == businessId && c.Status == CampaignStatus.Scheduled && c.StartDate <= now)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Status, CampaignStatus.Active));
        await Db.Campaigns.Where(c => c.BusinessId == businessId && c.Status == CampaignStatus.Active && c.EndDate != null && c.EndDate < now)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Status, CampaignStatus.Completed));
    }

    [HttpGet]
    public async Task<IActionResult> List([FromQuery] string? status, [FromQuery] string? q)
    {
        var b = await CurrentBusinessAsync();
        await RefreshStatusesAsync(b.Id);
        var query = Db.Campaigns.Where(c => c.BusinessId == b.Id);
        if (Enum.TryParse<CampaignStatus>(status, true, out var st)) query = query.Where(c => c.Status == st);
        if (!string.IsNullOrWhiteSpace(q)) query = query.Where(c => EF.Functions.ILike(c.Name, $"%{q}%"));
        var rows = await query.OrderByDescending(c => c.UpdatedAt)
            .Select(c => new
            {
                c,
                apps = c.Bookings.Count(x => x.Status == BookingStatus.Applied),
                accepted = c.Bookings.Count(x => x.Status == BookingStatus.Upcoming || x.Status == BookingStatus.InProgress || x.Status == BookingStatus.Completed),
            })
            .ToListAsync();
        var counts = await Db.Campaigns.Where(c => c.BusinessId == b.Id).GroupBy(c => c.Status)
            .Select(g => new { status = g.Key, count = g.Count() }).ToListAsync();
        return Ok(new
        {
            items = rows.Select(r => Dto(r.c, r.apps, r.accepted)),
            counts = Enum.GetValues<CampaignStatus>().ToDictionary(s => s.ToString(), s => counts.FirstOrDefault(x => x.status == s)?.count ?? 0),
        });
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> Get(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Campaigns.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (c == null) return NotFound();
        var apps = await Db.Bookings.CountAsync(x => x.CampaignId == id && x.Status == BookingStatus.Applied);
        return Ok(Dto(c, apps));
    }

    [HttpPost]
    public async Task<IActionResult> Create(CampaignRequest req)
    {
        var b = await CurrentBusinessAsync();
        var c = new Campaign { BusinessId = b.Id };
        Apply(c, req);
        Db.Campaigns.Add(c);
        await Db.SaveChangesAsync();
        return Ok(Dto(c));
    }

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> Update(Guid id, CampaignRequest req)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Campaigns.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (c == null) return NotFound();
        Apply(c, req);
        c.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(Dto(c));
    }

    [HttpPost("{id:guid}/publish")]
    public async Task<IActionResult> Publish(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Campaigns.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (c == null) return NotFound();
        var hasPlan = await Db.Subscriptions.AnyAsync(s => s.BusinessId == b.Id && (s.Status == SubscriptionStatus.Active || s.Status == SubscriptionStatus.Trial));
        if (!hasPlan) return StatusCode(402, new { message = "You cannot publish your campaign yet. Choose a plan to go live", code = "plan_required" });

        var errors = new List<string>();
        if (string.IsNullOrWhiteSpace(c.Name) || c.Name == "Untitled campaign") errors.Add("Add a campaign name");
        if (string.IsNullOrWhiteSpace(c.Details)) errors.Add("Add campaign details");
        var cfg = ParseJson(c.ConfigJson);
        if (!cfg.TryGetProperty("deliverables", out var d) || d.ValueKind != JsonValueKind.Array || d.GetArrayLength() == 0) errors.Add("Add at least one deliverable");
        if (errors.Count > 0) return BadRequest(new { message = errors[0], errors });

        var now = DateTime.UtcNow;
        c.Status = c.StartDate > now ? CampaignStatus.Scheduled : CampaignStatus.Active;
        c.StartDate ??= now;
        c.PublishedAt = now;
        c.UpdatedAt = now;
        await Db.SaveChangesAsync();
        return Ok(Dto(c));
    }

    [HttpPost("{id:guid}/close")]
    public async Task<IActionResult> Close(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Campaigns.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (c == null) return NotFound();
        c.Status = CampaignStatus.Completed;
        c.EndDate ??= DateTime.UtcNow;
        c.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(Dto(c));
    }

    [HttpPost("{id:guid}/duplicate")]
    public async Task<IActionResult> Duplicate(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var src = await Db.Campaigns.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (src == null) return NotFound();
        var c = new Campaign
        {
            BusinessId = b.Id, Name = src.Name + " (copy)", Details = src.Details, Type = src.Type, OfferSummary = src.OfferSummary,
            CreatorsNeeded = src.CreatorsNeeded, CoverUrl = src.CoverUrl, ConfigJson = src.ConfigJson,
        };
        Db.Campaigns.Add(c);
        await Db.SaveChangesAsync();
        return Ok(Dto(c));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var c = await Db.Campaigns.Include(x => x.Bookings).FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (c == null) return NotFound();
        if (c.Bookings.Count > 0) return BadRequest(new { message = "Campaigns with bookings can't be deleted. Close it instead." });
        Db.Campaigns.Remove(c);
        await Db.SaveChangesAsync();
        return NoContent();
    }

    /// <summary>Calendar feed: campaigns plus scheduled visits within a range.</summary>
    [HttpGet("calendar")]
    public async Task<IActionResult> Calendar([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        var b = await CurrentBusinessAsync();
        from = DateTime.SpecifyKind(from, DateTimeKind.Utc);
        to = DateTime.SpecifyKind(to, DateTimeKind.Utc);
        var campaigns = await Db.Campaigns
            .Where(c => c.BusinessId == b.Id && c.Status != CampaignStatus.Draft && (c.StartDate ?? c.CreatedAt) <= to && (c.EndDate == null || c.EndDate >= from))
            .ToListAsync();
        var visits = await Db.Bookings.Include(x => x.Creator).Include(x => x.Campaign).Include(x => x.Location)
            .Where(x => x.Campaign.BusinessId == b.Id && x.VisitAt >= from && x.VisitAt <= to)
            .Select(x => new { x.Id, x.VisitAt, status = x.Status.ToString(), creator = x.Creator.Name, campaign = x.Campaign.Name, location = x.Location != null ? x.Location.Name : null })
            .ToListAsync();
        return Ok(new { campaigns = campaigns.Select(c => Dto(c)), visits });
    }

    private static void Apply(Campaign c, CampaignRequest req)
    {
        if (req.Name != null) c.Name = string.IsNullOrWhiteSpace(req.Name) ? "Untitled campaign" : req.Name.Trim();
        if (req.Details != null) c.Details = req.Details;
        if (Enum.TryParse<CampaignType>(req.Type, true, out var t)) c.Type = t;
        if (req.OfferSummary != null) c.OfferSummary = req.OfferSummary;
        if (req.CreatorsNeeded is > 0) c.CreatorsNeeded = req.CreatorsNeeded.Value;
        c.StartDate = Utc(req.StartDate) ?? c.StartDate;
        if (req.Config is { } cfg)
        {
            c.ConfigJson = cfg.GetRawText();
            // "ongoing" campaigns have no end date
            if (cfg.TryGetProperty("ongoing", out var og) && og.ValueKind == JsonValueKind.True) c.EndDate = null;
            else if (req.EndDate != null) c.EndDate = Utc(req.EndDate);
        }
        else if (req.EndDate != null) c.EndDate = Utc(req.EndDate);
        if (req.ApplicationDeadline != null) c.ApplicationDeadline = Utc(req.ApplicationDeadline);
        if (req.CoverUrl != null) c.CoverUrl = req.CoverUrl == "" ? null : req.CoverUrl;
    }

    private static DateTime? Utc(DateTime? d) => d == null ? null : DateTime.SpecifyKind(d.Value, DateTimeKind.Utc);
}
