using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Controllers;

public record BusinessUpdate(
    string? Name, string? About, string? Category, string? LogoUrl, string? CoverUrl,
    string? Website, string? GoogleMapsUrl, string? Instagram, string? TikTok,
    string? HeardFrom, string? TeamSize, string? Goals, bool? OnboardingDismissed);

public record LocationRequest(
    string Name, string? Email, string? Address, string? City, string? Postcode, string? Phone,
    double? Lat, double? Lng, bool IsPrimary, System.Text.Json.JsonElement? OpeningHours);

[Route("api/business")]
public class BusinessController(AppDbContext db) : AppController(db)
{
    public static object Dto(Business b) => new
    {
        b.Id, b.Name, b.About, b.Category, b.LogoUrl, b.CoverUrl, b.Website, b.GoogleMapsUrl,
        b.Instagram, b.TikTok, b.HeardFrom, b.TeamSize, b.Goals, b.OnboardingDismissed, b.CreatedAt, b.UpdatedAt,
    };

    [HttpGet]
    public async Task<IActionResult> Get() => Ok(Dto(await CurrentBusinessAsync()));

    [HttpPut]
    public async Task<IActionResult> Update(BusinessUpdate req)
    {
        var b = await CurrentBusinessAsync();
        if (req.Name != null) b.Name = req.Name.Trim();
        if (req.About != null) b.About = req.About;
        if (req.Category != null) b.Category = req.Category;
        if (req.LogoUrl != null) b.LogoUrl = req.LogoUrl == "" ? null : req.LogoUrl;
        if (req.CoverUrl != null) b.CoverUrl = req.CoverUrl == "" ? null : req.CoverUrl;
        if (req.Website != null) b.Website = req.Website;
        if (req.GoogleMapsUrl != null) b.GoogleMapsUrl = req.GoogleMapsUrl;
        if (req.Instagram != null) b.Instagram = req.Instagram == "" ? null : req.Instagram.TrimStart('@');
        if (req.TikTok != null) b.TikTok = req.TikTok == "" ? null : req.TikTok.TrimStart('@');
        if (req.HeardFrom != null) b.HeardFrom = req.HeardFrom;
        if (req.TeamSize != null) b.TeamSize = req.TeamSize;
        if (req.Goals != null) b.Goals = req.Goals;
        if (req.OnboardingDismissed != null) b.OnboardingDismissed = req.OnboardingDismissed.Value;
        b.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(Dto(b));
    }

    /// <summary>Setup checklist shown in the sidebar ("2 of 4 done") and on the Steps page.</summary>
    [HttpGet("setup")]
    public async Task<IActionResult> Setup()
    {
        var b = await CurrentBusinessAsync();
        var hasLocation = await Db.Locations.AnyAsync(l => l.BusinessId == b.Id);
        var hasCampaign = await Db.Campaigns.AnyAsync(c => c.BusinessId == b.Id);
        var published = await Db.Campaigns.AnyAsync(c => c.BusinessId == b.Id && c.Status != CampaignStatus.Draft);
        var steps = new[]
        {
            new { key = "profile", title = "Complete your profile", done = !string.IsNullOrWhiteSpace(b.Name) && !string.IsNullOrWhiteSpace(b.About) && !string.IsNullOrWhiteSpace(b.Category) },
            new { key = "locations", title = "Add your locations", done = hasLocation },
            new { key = "campaign", title = "Create your first campaign", done = hasCampaign },
            new { key = "live", title = "Go live", done = published },
        };
        return Ok(new { steps, done = steps.Count(s => s.done), total = steps.Length, welcomed = b.OnboardingDismissed });
    }
}

[Route("api/locations")]
public class LocationsController(AppDbContext db) : AppController(db)
{
    private static object Dto(Location l) => new
    {
        l.Id, l.Name, l.Email, l.Address, l.City, l.Postcode, l.Phone, l.Lat, l.Lng, l.IsPrimary,
        openingHours = ParseJson(l.OpeningHoursJson),
    };

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var b = await CurrentBusinessAsync();
        var list = await Db.Locations.Where(l => l.BusinessId == b.Id).OrderByDescending(l => l.IsPrimary).ThenBy(l => l.Name).ToListAsync();
        return Ok(list.Select(Dto));
    }

    [HttpPost]
    public async Task<IActionResult> Create(LocationRequest req)
    {
        var b = await CurrentBusinessAsync();
        var l = new Location { BusinessId = b.Id };
        await Apply(l, req, b.Id);
        Db.Locations.Add(l);
        await Db.SaveChangesAsync();
        return Ok(Dto(l));
    }

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> Update(Guid id, LocationRequest req)
    {
        var b = await CurrentBusinessAsync();
        var l = await Db.Locations.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (l == null) return NotFound();
        await Apply(l, req, b.Id);
        await Db.SaveChangesAsync();
        return Ok(Dto(l));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var l = await Db.Locations.FirstOrDefaultAsync(x => x.Id == id && x.BusinessId == b.Id);
        if (l == null) return NotFound();
        Db.Locations.Remove(l);
        b.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return NoContent();
    }

    private async Task Apply(Location l, LocationRequest req, Guid businessId)
    {
        if (string.IsNullOrWhiteSpace(req.Name)) throw new BadHttpRequestException("Location name is required");
        l.Name = req.Name.Trim();
        l.Email = req.Email;
        l.Address = req.Address ?? "";
        l.City = string.IsNullOrWhiteSpace(req.City) ? "Baku" : req.City;
        l.Postcode = req.Postcode;
        l.Phone = req.Phone;
        l.Lat = req.Lat;
        l.Lng = req.Lng;
        if (req.OpeningHours is { } oh) l.OpeningHoursJson = oh.GetRawText();
        var anyOther = await Db.Locations.AnyAsync(x => x.BusinessId == businessId && x.Id != l.Id);
        l.IsPrimary = req.IsPrimary || !anyOther;
        await Db.Businesses.Where(x => x.Id == businessId).ExecuteUpdateAsync(s => s.SetProperty(x => x.UpdatedAt, DateTime.UtcNow));
        if (l.IsPrimary)
            await Db.Locations.Where(x => x.BusinessId == businessId && x.Id != l.Id && x.IsPrimary)
                .ExecuteUpdateAsync(s => s.SetProperty(x => x.IsPrimary, false));
    }
}
