using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Controllers;

public record CreatorCodeRequest(string Code);
public record CreatorReportRequest(string Reason, string? Details);
public record CreatorSupportRequest(string Topic, string Message);
public record CreatorVenueReportRequest(string Reason, string? Details);

/// <summary>Onboarding, venue profiles, blocking, reporting, support and account deletion for the creator app.</summary>
public partial class CreatorAppController
{
    // ----------------------------------------------------------- onboarding

    [HttpPost("auth/verify"), EnableRateLimiting("auth")]
    public async Task<IActionResult> VerifyEmail(CreatorCodeRequest req)
    {
        var u = await Db.Users.FindAsync(UserId);
        if (u == null) return Unauthorized();
        if (u.VerificationCode == null || u.VerificationCode != req.Code?.Trim() || u.VerificationCodeExpiresAt < DateTime.UtcNow)
        {
            if (u.VerificationCode != null && attempts.Fail("verify", u.Id.ToString()))
            {
                u.VerificationCode = null;
                await Db.SaveChangesAsync();
                return BadRequest(new { message = "Too many wrong codes. Request a new code and try again." });
            }
            return BadRequest(new { message = "That code is incorrect or expired" });
        }
        attempts.Reset("verify", u.Id.ToString());
        u.EmailVerified = true;
        u.VerificationCode = null;
        await Db.SaveChangesAsync();
        return Ok(new { ok = true });
    }

    [HttpPost("auth/resend"), EnableRateLimiting("auth")]
    public async Task<IActionResult> ResendCode()
    {
        var u = await Db.Users.FindAsync(UserId);
        if (u == null) return Unauthorized();
        u.VerificationCode = Services.AuthService.NewCode();
        u.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        attempts.Reset("verify", u.Id.ToString());
        await Db.SaveChangesAsync();
        if (!await SendCodeAsync(u))
            return StatusCode(502, new { message = "We couldn't send the email just now. Try again in a moment." });
        // In development the code also comes back in the response.
        return Ok(new { devCode = env.IsDevelopment() ? u.VerificationCode : null });
    }

    /// <summary>Sends the profile for review; a refused profile goes back in the queue.</summary>
    [HttpPost("me/submit")]
    public async Task<IActionResult> SubmitForReview()
    {
        var c = await CurrentCreatorAsync();
        var u = await Db.Users.FindAsync(UserId);
        if (c == null || u == null) return NotACreator();
        if (c.ReviewStatus != "Approved") { c.ReviewStatus = "Pending"; c.ReviewNote = null; }
        await Db.SaveChangesAsync();
        return Ok(await ProfileAsync(c, u));
    }

    [HttpDelete("me")]
    public async Task<IActionResult> DeleteAccount()
    {
        var c = await CurrentCreatorAsync();
        var u = await Db.Users.FindAsync(UserId);
        if (c == null || u == null) return NotACreator();
        // Venues keep their history, so the profile is anonymised rather than removed.
        await Db.Bookings.Where(b => b.CreatorId == c.Id && (b.Status == BookingStatus.Applied || b.Status == BookingStatus.Upcoming))
            .ExecuteUpdateAsync(s => s.SetProperty(b => b.Status, BookingStatus.Cancelled).SetProperty(b => b.CancelledBy, "creator")
                .SetProperty(b => b.CancelReason, "Account deleted").SetProperty(b => b.ClosedAt, DateTime.UtcNow));
        c.Name = "Deleted creator";
        c.Handle = $"deleted-{c.Id.ToString()[..8]}";
        c.AvatarUrl = null; c.Bio = null; c.Instagram = null; c.TikTok = null; c.UserId = null;
        await Db.UserLogins.Where(l => l.UserId == u.Id).ExecuteDeleteAsync();
        await Db.BlockedVenues.Where(x => x.CreatorId == c.Id).ExecuteDeleteAsync();
        Db.Users.Remove(u);
        await Db.SaveChangesAsync();
        return NoContent();
    }

    // --------------------------------------------------------------- venues

    [HttpGet("venues/{id:guid}")]
    public async Task<IActionResult> Venue(Guid id)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var biz = await Db.Businesses.FirstOrDefaultAsync(b => b.Id == id);
        if (biz == null) return NotFound();
        var locations = await Db.Locations.Where(l => l.BusinessId == id).OrderByDescending(l => l.IsPrimary).ToListAsync();
        var live = await Db.Campaigns.Include(c => c.Business)
            .Where(c => c.BusinessId == id && (c.Status == CampaignStatus.Active || c.Status == CampaignStatus.Scheduled)).ToListAsync();
        var shaped = await ShapeAsync(live, me);
        var stats = (await VenueStatsAsync([id])).GetValueOrDefault(id);
        var reviews = await Db.Bookings.Include(b => b.Creator).Include(b => b.Campaign)
            .Where(b => b.Campaign.BusinessId == id && b.CreatorRating != null && b.CreatorFeedback != null)
            .OrderByDescending(b => b.CreatorFeedbackAt).Take(10).ToListAsync();
        return Ok(new
        {
            biz.Id, biz.Name, category = biz.Category ?? "", biz.About, biz.Website, biz.Instagram, logoUrl = biz.LogoUrl, coverUrl = biz.CoverUrl,
            rating = stats?.Rating ?? 0, collabs = stats?.Collabs ?? 0,
            blocked = await Db.BlockedVenues.AnyAsync(x => x.CreatorId == me.Id && x.BusinessId == id),
            locations = locations.Select(l => new { l.Id, l.Name, l.Address, l.City, l.Lat, l.Lng, hours = ParseJson(l.OpeningHoursJson) }),
            campaigns = shaped.Select(s => (object)s.dto),
            reviews = reviews.Select(b => new { creator = b.Creator.Name, rating = b.CreatorRating, quote = b.CreatorFeedback, campaign = b.Campaign.Name, at = b.CreatorFeedbackAt }),
        });
    }

    [HttpGet("blocked-venues")]
    public async Task<IActionResult> BlockedVenues()
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var rows = await Db.BlockedVenues.Where(x => x.CreatorId == me.Id)
            .Join(Db.Businesses, x => x.BusinessId, b => b.Id, (x, b) => new { b.Id, b.Name, b.Category, b.LogoUrl, x.CreatedAt }).ToListAsync();
        return Ok(rows);
    }

    [HttpPost("venues/{id:guid}/block")]
    public async Task<IActionResult> Block(Guid id)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        if (!await Db.Businesses.AnyAsync(b => b.Id == id)) return NotFound();
        if (!await Db.BlockedVenues.AnyAsync(x => x.CreatorId == me.Id && x.BusinessId == id))
        {
            Db.BlockedVenues.Add(new BlockedVenue { CreatorId = me.Id, BusinessId = id });
            await Db.SaveChangesAsync();
        }
        return NoContent();
    }

    [HttpDelete("venues/{id:guid}/block")]
    public async Task<IActionResult> Unblock(Guid id)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        await Db.BlockedVenues.Where(x => x.CreatorId == me.Id && x.BusinessId == id).ExecuteDeleteAsync();
        return NoContent();
    }

    [HttpPost("venues/{id:guid}/report")]
    public async Task<IActionResult> ReportVenue(Guid id, CreatorVenueReportRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        Db.SupportTickets.Add(new SupportTicket { CreatorId = me.Id, Topic = $"Venue report: {req.Reason}", Message = $"Venue {id}\n{req.Details}" });
        await Db.SaveChangesAsync();
        return NoContent();
    }

    // ------------------------------------------------------ report + support

    [HttpPost("bookings/{id:guid}/report")]
    public async Task<IActionResult> ReportBooking(Guid id, CreatorReportRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var b = await Db.Bookings.FirstOrDefaultAsync(x => x.Id == id && x.CreatorId == me.Id);
        if (b == null) return NotFound();
        if (string.IsNullOrWhiteSpace(req.Reason)) return BadRequest(new { message = "Pick what went wrong" });
        Db.SupportTickets.Add(new SupportTicket { CreatorId = me.Id, Topic = $"Booking report: {req.Reason}", Message = $"Booking {id}\n{req.Details}" });
        await Db.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("support")]
    public async Task<IActionResult> Support(CreatorSupportRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        if (string.IsNullOrWhiteSpace(req.Message)) return BadRequest(new { message = "Write a message first" });
        Db.SupportTickets.Add(new SupportTicket { CreatorId = me.Id, Topic = req.Topic, Message = req.Message });
        await Db.SaveChangesAsync();
        return NoContent();
    }
}
