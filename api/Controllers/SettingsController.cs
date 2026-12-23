using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record AccountUpdate(string? FirstName, string? LastName, string? Phone, string? AvatarUrl, string? Language, bool? ReceiveCreatorOffers);
public record ChangePasswordRequest(string? CurrentPassword, string NewPassword);
public record ChangeEmailRequest(string Email, string? Password);
public record DeleteAccountRequest(string Confirm);
public record CardRequest(string Number, string Expiry, string Cvc, string? Name);
public record BillingDetailsRequest(string? CompanyName, string? TaxId, string? BillingEmail, string? BillingAddress);
public record SubscribeRequest(string Interval);
public record CancelSubscriptionRequest(string Reason, string? Feedback);
public record SupportRequest(string Topic, string Message);

[Route("api/account")]
public class AccountController(AppDbContext db, AuthService auth, IEmailSender email, ILogger<AccountController> log) : AppController(db)
{
    [HttpPut]
    public async Task<IActionResult> Update(AccountUpdate req)
    {
        var u = await Db.Users.FindAsync(UserId);
        if (u == null) return Unauthorized();
        if (req.FirstName != null) u.FirstName = req.FirstName.Trim();
        if (req.LastName != null) u.LastName = req.LastName.Trim();
        if (req.Phone != null) u.Phone = req.Phone.Trim();
        if (req.AvatarUrl != null) u.AvatarUrl = req.AvatarUrl == "" ? null : req.AvatarUrl;
        if (req.Language is "en" or "az" or "ru") u.Language = req.Language;
        if (req.ReceiveCreatorOffers != null) u.ReceiveCreatorOffers = req.ReceiveCreatorOffers.Value;
        u.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(await UserResultAsync(u));
    }

    [HttpPost("password")]
    public async Task<IActionResult> Password(ChangePasswordRequest req)
    {
        var u = await Db.Users.FindAsync(UserId);
        if (u == null) return Unauthorized();
        if (!string.IsNullOrEmpty(u.PasswordHash) && !auth.Verify(u, req.CurrentPassword ?? ""))
            return BadRequest(new { message = "Current password is incorrect" });
        if (req.NewPassword.Length < 8) return BadRequest(new { message = "Password must be at least 8 characters" });
        u.PasswordHash = auth.Hash(u, req.NewPassword);
        u.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(await UserResultAsync(u));
    }

    [HttpPost("email")]
    public async Task<IActionResult> Email(ChangeEmailRequest req)
    {
        var u = await Db.Users.FindAsync(UserId);
        if (u == null) return Unauthorized();
        var mail = req.Email.Trim().ToLowerInvariant();
        if (!mail.Contains('@')) return BadRequest(new { message = "Enter a valid email address" });
        if (!string.IsNullOrEmpty(u.PasswordHash) && !auth.Verify(u, req.Password ?? ""))
            return BadRequest(new { message = "Password is incorrect" });
        if (await Db.Users.AnyAsync(x => x.Email == mail && x.Id != u.Id)) return Conflict(new { message = "That email is already in use" });
        u.Email = mail;
        u.EmailVerified = false;
        u.VerificationCode = AuthService.NewCode();
        u.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        await Db.SaveChangesAsync();
        try { await email.SendAsync(mail, "Verify your email", $"Your WeCollab code is {u.VerificationCode}"); }
        catch (Exception ex) { log.LogError(ex, "Could not email {To} the verification code", mail); }
        return Ok(await UserResultAsync(u));
    }

    [HttpDelete]
    public async Task<IActionResult> Delete(DeleteAccountRequest req)
    {
        if (req.Confirm != "DELETE") return BadRequest(new { message = "Type DELETE to confirm" });
        var u = await Db.Users.Include(x => x.Business).FirstOrDefaultAsync(x => x.Id == UserId);
        if (u == null) return Unauthorized();
        if (u.Business != null)
        {
            var bid = u.Business.Id;
            await Db.ContentItems.Where(x => x.Booking.Campaign.BusinessId == bid).ExecuteDeleteAsync();
            await Db.BookingEvents.Where(e => Db.Bookings.Any(x => x.Id == e.BookingId && x.Campaign.BusinessId == bid)).ExecuteDeleteAsync();
            await Db.Bookings.Where(x => x.Campaign.BusinessId == bid).ExecuteDeleteAsync();
            await Db.Campaigns.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.Locations.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.Invoices.Where(i => Db.Subscriptions.Any(s => s.Id == i.SubscriptionId && s.BusinessId == bid)).ExecuteDeleteAsync();
            await Db.Subscriptions.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.NotificationSettings.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.BlockedCreators.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.SupportTickets.Where(x => x.BusinessId == bid).ExecuteDeleteAsync();
            await Db.Businesses.Where(x => x.Id == bid).ExecuteDeleteAsync();
        }
        await Db.Users.Where(x => x.Id == u.Id).ExecuteDeleteAsync();
        return NoContent();
    }
}

[Route("api/notifications")]
public class NotificationsController(AppDbContext db) : AppController(db)
{
    [HttpGet]
    public async Task<IActionResult> Get()
    {
        var b = await CurrentBusinessAsync();
        var n = await Db.NotificationSettings.FirstOrDefaultAsync(x => x.BusinessId == b.Id);
        if (n == null)
        {
            n = new NotificationSettings { BusinessId = b.Id, PreferencesJson = NotificationDefaults.Json };
            Db.NotificationSettings.Add(n);
            await Db.SaveChangesAsync();
        }
        return Ok(new { preferences = ParseJson(n.PreferencesJson), n.UpdatedAt });
    }

    [HttpPut]
    public async Task<IActionResult> Put(Dictionary<string, bool> prefs)
    {
        var b = await CurrentBusinessAsync();
        var n = await Db.NotificationSettings.FirstOrDefaultAsync(x => x.BusinessId == b.Id);
        if (n == null) { n = new NotificationSettings { BusinessId = b.Id }; Db.NotificationSettings.Add(n); }
        n.PreferencesJson = ToJson(prefs);
        n.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(new { preferences = ParseJson(n.PreferencesJson), n.UpdatedAt });
    }
}

[Route("api/billing")]
public class BillingController(AppDbContext db) : AppController(db)
{
    public const decimal MonthlyPrice = 100;
    public const decimal YearlyMonthlyPrice = 80;

    private async Task<Subscription?> Sub(Guid businessId) =>
        await Db.Subscriptions.Include(s => s.Invoices).FirstOrDefaultAsync(s => s.BusinessId == businessId);

    private static object Dto(Subscription? s) => s == null ? new { subscription = (object?)null } : new
    {
        subscription = (object)new
        {
            s.Id, s.Plan, s.Price, s.Currency, s.Interval, status = s.Status.ToString(), s.StartedAt, s.RenewsAt, s.CancelledAt,
            s.CardBrand, s.CardLast4, s.CardExpiry, s.BillingEmail, s.CompanyName, s.TaxId, s.BillingAddress,
            invoices = s.Invoices.OrderByDescending(i => i.IssuedAt).Select(i => new { i.Id, i.Number, i.Amount, i.Status, i.IssuedAt, description = $"{s.Plan}, {(s.Interval == "year" ? "yearly" : "monthly")}" }),
        },
    };

    [HttpGet]
    public async Task<IActionResult> Get() => Ok(Dto(await Sub((await CurrentBusinessAsync()).Id)));

    /// <summary>Starts or changes the plan. Payment capture is mocked: a paid invoice is recorded immediately.</summary>
    [HttpPost("subscribe")]
    public async Task<IActionResult> Subscribe(SubscribeRequest req)
    {
        var b = await CurrentBusinessAsync();
        var yearly = req.Interval == "year";
        var s = await Sub(b.Id);
        if (s == null) { s = new Subscription { BusinessId = b.Id, CompanyName = b.Name }; Db.Subscriptions.Add(s); }
        s.Interval = yearly ? "year" : "month";
        s.Price = yearly ? YearlyMonthlyPrice : MonthlyPrice;
        s.Status = SubscriptionStatus.Active;
        s.CancelledAt = null;
        s.CancelReason = null;
        s.StartedAt = DateTime.UtcNow;
        s.RenewsAt = yearly ? DateTime.UtcNow.AddYears(1) : DateTime.UtcNow.AddMonths(1);
        var amount = yearly ? YearlyMonthlyPrice * 12 : MonthlyPrice;
        var count = await Db.Invoices.CountAsync() + 1;
        Db.Invoices.Add(new Invoice { SubscriptionId = s.Id, Amount = amount, Number = $"WC-{DateTime.UtcNow:yyyy}-{count:D5}" });
        await Db.SaveChangesAsync();
        return Ok(Dto(await Sub(b.Id)));
    }

    [HttpPost("cancel")]
    public async Task<IActionResult> Cancel(CancelSubscriptionRequest req)
    {
        var b = await CurrentBusinessAsync();
        var s = await Sub(b.Id);
        if (s == null) return NotFound();
        if (string.IsNullOrWhiteSpace(req.Reason)) return BadRequest(new { message = "Tell us why you're leaving" });
        s.Status = SubscriptionStatus.Cancelled;
        s.CancelledAt = DateTime.UtcNow;
        s.CancelReason = req.Reason;
        s.CancelFeedback = req.Feedback;
        await Db.SaveChangesAsync();
        return Ok(Dto(s));
    }

    [HttpPost("resume")]
    public async Task<IActionResult> Resume()
    {
        var b = await CurrentBusinessAsync();
        var s = await Sub(b.Id);
        if (s == null) return NotFound();
        s.Status = SubscriptionStatus.Active;
        s.CancelledAt = null;
        if (s.RenewsAt < DateTime.UtcNow) s.RenewsAt = s.Interval == "year" ? DateTime.UtcNow.AddYears(1) : DateTime.UtcNow.AddMonths(1);
        await Db.SaveChangesAsync();
        return Ok(Dto(s));
    }

    [HttpPut("card")]
    public async Task<IActionResult> Card(CardRequest req)
    {
        var b = await CurrentBusinessAsync();
        var digits = new string(req.Number.Where(char.IsDigit).ToArray());
        if (digits.Length is < 12 or > 19) return BadRequest(new { message = "Enter a valid card number" });
        if (!System.Text.RegularExpressions.Regex.IsMatch(req.Expiry ?? "", @"^(0[1-9]|1[0-2])\/\d{2}$")) return BadRequest(new { message = "Use MM/YY for the expiry date" });
        var s = await Sub(b.Id);
        if (s == null) { s = new Subscription { BusinessId = b.Id, Status = SubscriptionStatus.Trial }; Db.Subscriptions.Add(s); }
        s.CardLast4 = digits[^4..];
        s.CardBrand = digits[0] switch { '4' => "Visa", '5' => "Mastercard", '3' => "Amex", _ => "Card" };
        s.CardExpiry = req.Expiry;
        await Db.SaveChangesAsync();
        return Ok(Dto(s));
    }

    [HttpPut("details")]
    public async Task<IActionResult> Details(BillingDetailsRequest req)
    {
        var b = await CurrentBusinessAsync();
        var s = await Sub(b.Id);
        if (s == null) { s = new Subscription { BusinessId = b.Id, Status = SubscriptionStatus.Trial }; Db.Subscriptions.Add(s); }
        s.CompanyName = req.CompanyName;
        s.TaxId = req.TaxId;
        s.BillingEmail = req.BillingEmail;
        s.BillingAddress = req.BillingAddress;
        await Db.SaveChangesAsync();
        return Ok(Dto(s));
    }

    [HttpGet("invoices/{id:guid}")]
    public async Task<IActionResult> Invoice(Guid id)
    {
        var b = await CurrentBusinessAsync();
        var s = await Sub(b.Id);
        var inv = s?.Invoices.FirstOrDefault(i => i.Id == id);
        if (s == null || inv == null) return NotFound();
        var html = $"""
            <html><head><meta charset="utf-8"><title>{inv.Number}</title></head>
            <body style="font-family:sans-serif;max-width:640px;margin:40px auto;color:#2A1A3E">
            <h1>WeCollab</h1><h2>Invoice {inv.Number}</h2>
            <p>Date: {inv.IssuedAt:dd MMM yyyy}<br/>Billed to: {s.CompanyName} {(s.TaxId != null ? "· VÖEN " + s.TaxId : "")}</p>
            <table style="width:100%;border-collapse:collapse"><tr><td>{s.Plan}, {(s.Interval == "year" ? "yearly" : "monthly")}</td><td style="text-align:right">{inv.Amount:0} {s.Currency}</td></tr></table>
            <p>Status: {inv.Status}</p></body></html>
            """;
        return File(Encoding.UTF8.GetBytes(html), "text/html", $"{inv.Number}.html");
    }
}

[Route("api/support")]
public class SupportController(AppDbContext db, IEmailSender email, ILogger<SupportController> log) : AppController(db)
{
    [HttpPost]
    public async Task<IActionResult> Create(SupportRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Message)) return BadRequest(new { message = "Tell us what happened" });
        var b = await CurrentBusinessAsync();
        Db.SupportTickets.Add(new SupportTicket { BusinessId = b.Id, Topic = req.Topic, Message = req.Message });
        await Db.SaveChangesAsync();
        // The ticket is already stored, so a mail outage shouldn't fail the request.
        try { await email.SendAsync("hello@wecollab.az", $"[Support] {req.Topic}", req.Message); }
        catch (Exception ex) { log.LogError(ex, "Could not email the support ticket"); }
        return Ok(new { });
    }
}

public record LeadRequest(string Kind, string Email, string? Name, string? Company, string? Phone, string? Message);

[Route("api/public")]
[AllowAnonymous]
public class PublicController(AppDbContext db) : AppController(db)
{
    [HttpPost("leads")]
    public async Task<IActionResult> Lead(LeadRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Email) || !req.Email.Contains('@')) return BadRequest(new { message = "Enter a valid email address" });
        Db.Leads.Add(new Lead { Kind = req.Kind, Email = req.Email.Trim(), Name = req.Name, Company = req.Company, Phone = req.Phone, Message = req.Message });
        await Db.SaveChangesAsync();
        return Ok(new { });
    }

    [HttpGet("reels")]
    public async Task<IActionResult> Reels() => Ok(await Db.LandingReels.Where(r => r.Active).OrderBy(r => r.SortOrder)
        .Select(r => new { r.Id, r.Handle, r.AvatarUrl, r.PosterUrl, r.VideoUrl, r.InstagramUrl, r.Venue, r.Views }).ToListAsync());

    [HttpGet("blog")]
    public async Task<IActionResult> Blog([FromQuery] string? category)
    {
        var q = Db.BlogPosts.AsQueryable();
        if (!string.IsNullOrWhiteSpace(category) && category != "All") q = q.Where(p => p.Category == category);
        var posts = await q.OrderByDescending(p => p.Featured).ThenByDescending(p => p.PublishedAt)
            .Select(p => new { p.Slug, p.Title, p.Excerpt, p.Category, p.CoverUrl, p.Author, p.AuthorAvatarUrl, p.ReadMinutes, p.Featured, p.PublishedAt })
            .ToListAsync();
        return Ok(posts);
    }

    [HttpGet("blog/{slug}")]
    public async Task<IActionResult> Post(string slug)
    {
        var p = await Db.BlogPosts.FirstOrDefaultAsync(x => x.Slug == slug);
        if (p == null) return NotFound();
        var related = await Db.BlogPosts.Where(x => x.Slug != slug).OrderByDescending(x => x.PublishedAt).Take(3)
            .Select(x => new { x.Slug, x.Title, x.Excerpt, x.Category, x.CoverUrl, x.Author, x.AuthorAvatarUrl, x.ReadMinutes, x.PublishedAt }).ToListAsync();
        return Ok(new { post = p, related });
    }
}

[Route("api/uploads")]
public class UploadsController(AppDbContext db, IWebHostEnvironment env, IConfiguration config, IHttpClientFactory http) : AppController(db)
{
    private static readonly string[] Allowed = [".jpg", ".jpeg", ".png", ".webp", ".gif", ".mp4", ".mov"];

    [HttpPost, RequestSizeLimit(50_000_000)]
    public async Task<IActionResult> Upload(IFormFile file)
    {
        var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
        if (!Allowed.Contains(ext)) return BadRequest(new { message = "Unsupported file type" });
        var name = $"{Guid.NewGuid():N}{ext}";

        // Persistent object storage in production (container disks are ephemeral).
        var sbUrl = config["Storage:SupabaseUrl"]?.TrimEnd('/');
        var sbKey = config["Storage:ServiceKey"];
        if (!string.IsNullOrEmpty(sbUrl) && !string.IsNullOrEmpty(sbKey))
        {
            var bucket = config["Storage:Bucket"] ?? "uploads";
            using var req = new HttpRequestMessage(HttpMethod.Post, $"{sbUrl}/storage/v1/object/{bucket}/{name}");
            req.Headers.Authorization = new("Bearer", sbKey);
            req.Headers.Add("apikey", sbKey);
            req.Content = new StreamContent(file.OpenReadStream());
            req.Content.Headers.ContentType = new(string.IsNullOrEmpty(file.ContentType) ? "application/octet-stream" : file.ContentType);
            var res = await http.CreateClient().SendAsync(req);
            if (!res.IsSuccessStatusCode) return StatusCode(502, new { message = "Upload failed" });
            return Ok(new { url = $"{sbUrl}/storage/v1/object/public/{bucket}/{name}" });
        }

        var dir = Path.Combine(env.ContentRootPath, "wwwroot", "uploads");
        Directory.CreateDirectory(dir);
        await using (var fs = System.IO.File.Create(Path.Combine(dir, name))) await file.CopyToAsync(fs);
        return Ok(new { url = $"/uploads/{name}" });
    }
}
