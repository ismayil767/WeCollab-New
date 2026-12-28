using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record CreatorSignupRequest(string Name, string Email, string Password);
public record CreatorProfileRequest(
    string? Name, string? Handle, string? Bio, string? City, string? Instagram, string? TikTok,
    List<string>? Categories, string? Phone, string? AvatarUrl, string? Language);
public record CreatorApplyRequest(Guid CampaignId, List<DateTime>? Slots, int? Guests, string? Message);
public record CreatorSlotRequest(DateTime Slot);
public record CreatorWithdrawRequest(string? Reason);
public record CreatorContentRequest(string Type, string? Platform, string? Url, string? ThumbnailUrl);
public record CreatorRatingRequest(int Rating, string? Feedback);

/// <summary>
/// The creator-facing surface used by the mobile app. Business-side screens keep using
/// <c>/api/campaigns</c> and <c>/api/bookings</c>; this controller reads and writes the same rows from the
/// creator's side, so an application sent here shows up in the venue's dashboard and vice versa.
/// </summary>
[Route("api/creator")]
public partial class CreatorAppController(AppDbContext db, AuthService auth, IWebHostEnvironment env, IEmailSender email, CodeAttempts attempts, ILogger<CreatorAppController> log) : AppController(db)
{
    /// <summary>Sends the verification code; a mail outage mustn't block sign up.</summary>
    private async Task<bool> SendCodeAsync(User u)
    {
        try { await email.SendAsync(u.Email, "Verify your email", $"Your WeCollab code is {u.VerificationCode}"); return true; }
        catch (Exception ex) { log.LogError(ex, "Could not email {To} the verification code", u.Email); return false; }
    }

    private static readonly BookingStatus[] TakingASpot = [BookingStatus.Upcoming, BookingStatus.InProgress, BookingStatus.Completed];

    // ---------------------------------------------------------------- auth

    [AllowAnonymous, HttpPost("auth/register"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Register(CreatorSignupRequest req)
    {
        var mail = (req.Email ?? "").Trim().ToLowerInvariant();
        var name = (req.Name ?? "").Trim();
        if (name.Length < 2) return BadRequest(new { message = "Enter your name" });
        if (!mail.Contains('@')) return BadRequest(new { message = "Enter a valid email address" });
        if ((req.Password ?? "").Length < 8) return BadRequest(new { message = "Password must be at least 8 characters" });
        if (await Db.Users.AnyAsync(u => u.Email == mail)) return Conflict(new { message = "An account with this email already exists" });

        var parts = name.Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
        var user = new User { Email = mail, FirstName = parts[0], LastName = parts.Length > 1 ? parts[1] : "", Role = UserRole.Creator };
        user.PasswordHash = auth.Hash(user, req.Password!);
        var creator = new Creator
        {
            UserId = user.Id, Name = name, Handle = await UniqueHandleAsync(name),
            Verified = false, ReviewStatus = "Pending", Categories = "", AgeJson = "[]", LocationJson = "[]",
        };
        user.VerificationCode = AuthService.NewCode();
        user.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        Db.Users.Add(user);
        Db.Creators.Add(creator);
        await Db.SaveChangesAsync();
        await SendCodeAsync(user);
        return Ok(new { token = auth.CreateToken(user), creator = await ProfileAsync(creator, user), devCode = env.IsDevelopment() ? user.VerificationCode : null });
    }

    [AllowAnonymous, HttpPost("auth/login"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Login(LoginRequest req)
    {
        var mail = (req.Email ?? "").Trim().ToLowerInvariant();
        var user = await Db.Users.FirstOrDefaultAsync(u => u.Email == mail);
        if (user == null || !auth.Verify(user, req.Password ?? ""))
            return Unauthorized(new { message = "Incorrect email or password" });
        var creator = await Db.Creators.FirstOrDefaultAsync(c => c.UserId == user.Id);
        if (creator == null)
            return Unauthorized(new { message = "This email belongs to a business account. Use the WeCollab business app instead." });
        return Ok(new { token = auth.CreateToken(user), creator = await ProfileAsync(creator, user) });
    }

    private async Task<string> UniqueHandleAsync(string name)
    {
        var slug = Regex.Replace(name.ToLowerInvariant(), "[^a-z0-9]+", ".").Trim('.');
        if (slug.Length == 0) slug = "creator";
        var handle = slug;
        for (var i = 2; await Db.Creators.AnyAsync(c => c.Handle == handle); i++) handle = $"{slug}{i}";
        return handle;
    }

    private async Task<Creator?> CurrentCreatorAsync() => await Db.Creators.FirstOrDefaultAsync(c => c.UserId == UserId);

    private IActionResult NotACreator() => StatusCode(403, new { message = "This account has no creator profile" });

    // -------------------------------------------------------------- profile

    private async Task<object> ProfileAsync(Creator c, User u)
    {
        var done = await Db.Bookings.CountAsync(b => b.CreatorId == c.Id && b.Status == BookingStatus.Completed);
        var lost = await Db.Bookings.CountAsync(b => b.CreatorId == c.Id && (b.Status == BookingStatus.NoShow || (b.Status == BookingStatus.Cancelled && b.CancelledBy == "creator")));
        var reviews = await Db.Bookings.Include(b => b.Campaign).ThenInclude(x => x.Business)
            .Where(b => b.CreatorId == c.Id && b.Feedback != null && b.Rating != null)
            .OrderByDescending(b => b.FeedbackAt).Take(10).ToListAsync();
        var portfolio = await Db.ContentItems.Where(x => x.Booking.CreatorId == c.Id && x.ThumbnailUrl != null)
            .OrderByDescending(x => x.PostedAt).Select(x => x.ThumbnailUrl!).Take(12).ToListAsync();
        var categories = c.Categories.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        return new
        {
            c.Id, c.Name, c.Handle, c.AvatarUrl, c.Bio, c.City, c.Verified, c.Followers, c.Reach30d, c.AvgViews, c.EngagementRate,
            c.Instagram, c.TikTok, c.Categories, interests = categories, c.ReviewStatus, c.ReviewNote, emailVerified = u.EmailVerified, language = u.Language, c.CollabsCompleted, c.CollabsCancelled, c.NoShows, c.Rating,
            email = u.Email, phone = u.Phone, memberSince = u.CreatedAt, portfolio,
            completionRate = done + lost == 0 ? 100 : (int)Math.Round(done * 100.0 / (done + lost)),
            reviews = reviews.Select(b => new { venueName = b.Campaign.Business.Name, rating = b.Rating, quote = b.Feedback, campaignName = b.Campaign.Name, at = b.FeedbackAt ?? b.CompletedAt ?? b.AppliedAt }),
        };
    }

    [HttpGet("me")]
    public async Task<IActionResult> Me()
    {
        var c = await CurrentCreatorAsync();
        var u = await Db.Users.FindAsync(UserId);
        return c == null || u == null ? NotACreator() : Ok(await ProfileAsync(c, u));
    }

    [HttpPut("me")]
    public async Task<IActionResult> UpdateMe(CreatorProfileRequest req)
    {
        var c = await CurrentCreatorAsync();
        var u = await Db.Users.FindAsync(UserId);
        if (c == null || u == null) return NotACreator();
        if (!string.IsNullOrWhiteSpace(req.Name)) { c.Name = req.Name.Trim(); var p = c.Name.Split(' ', 2); u.FirstName = p[0]; u.LastName = p.Length > 1 ? p[1] : ""; }
        if (!string.IsNullOrWhiteSpace(req.Handle))
        {
            var h = req.Handle.Trim().TrimStart('@').ToLowerInvariant();
            if (h != c.Handle && await Db.Creators.AnyAsync(x => x.Handle == h)) return Conflict(new { message = "That handle is taken" });
            c.Handle = h;
        }
        if (req.Bio != null) c.Bio = req.Bio;
        if (!string.IsNullOrWhiteSpace(req.City)) c.City = req.City.Trim();
        if (req.Instagram != null) c.Instagram = req.Instagram.Trim().TrimStart('@');
        if (req.TikTok != null) c.TikTok = req.TikTok.Trim().TrimStart('@');
        if (req.Categories != null) c.Categories = string.Join(",", req.Categories.Select(x => x.Trim()).Where(x => x.Length > 0));
        if (req.Phone != null) u.Phone = req.Phone;
        if (req.AvatarUrl != null) c.AvatarUrl = req.AvatarUrl;
        if (!string.IsNullOrWhiteSpace(req.Language)) u.Language = req.Language;
        u.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(await ProfileAsync(c, u));
    }

    // ------------------------------------------------------------ campaigns

    private static string? Str(JsonElement e, string key) =>
        e.ValueKind == JsonValueKind.Object && e.TryGetProperty(key, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString() : null;

    private static int? Int(JsonElement e, string key) =>
        e.ValueKind == JsonValueKind.Object && e.TryGetProperty(key, out var v) && v.ValueKind == JsonValueKind.Number && v.TryGetInt32(out var i) ? i : null;

    private static bool Flag(JsonElement e, string key) =>
        e.ValueKind == JsonValueKind.Object && e.TryGetProperty(key, out var v) && v.ValueKind == JsonValueKind.True;

    private static IEnumerable<JsonElement> Items(JsonElement e, string key) =>
        e.ValueKind == JsonValueKind.Object && e.TryGetProperty(key, out var v) && v.ValueKind == JsonValueKind.Array ? v.EnumerateArray() : [];

    private static List<string> Strings(JsonElement e, string key) =>
        Items(e, key).Where(x => x.ValueKind == JsonValueKind.String).Select(x => x.GetString()!).ToList();

    private static string DaysLabel(List<string> days)
    {
        if (days.Count == 0 || days.Count >= 7) return "Any day";
        var set = days.Select(d => d[..Math.Min(3, d.Length)].ToLowerInvariant()).ToHashSet();
        if (set.SetEquals(["mon", "tue", "wed", "thu", "fri"])) return "Weekdays only";
        if (set.SetEquals(["sat", "sun"])) return "Weekends only";
        return string.Join(", ", days);
    }

    private sealed record VenueStats(int Collabs, double Rating);

    private async Task<Dictionary<Guid, VenueStats>> VenueStatsAsync(IEnumerable<Guid> businessIds)
    {
        var ids = businessIds.Distinct().ToList();
        var rows = await Db.Bookings.Where(b => ids.Contains(b.Campaign.BusinessId) && b.Status == BookingStatus.Completed)
            .GroupBy(b => b.Campaign.BusinessId)
            .Select(g => new { id = g.Key, n = g.Count(), rating = g.Where(x => x.CreatorRating != null).Average(x => (double?)x.CreatorRating) })
            .ToListAsync();
        return rows.ToDictionary(r => r.id, r => new VenueStats(r.n, Math.Round(r.rating ?? 0, 1)));
    }

    private static int MatchScore(Creator me, int minFollowers, List<string> categories)
    {
        // A transparent heuristic, not a model: followers clear the bar (40), category overlap (up to 40), a base of 20.
        var score = 20;
        if (me.Followers >= minFollowers) score += 40;
        var mine = me.Categories.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Select(x => x.ToLowerInvariant()).ToHashSet();
        if (categories.Count == 0) score += 20;
        else score += (int)Math.Round(40.0 * categories.Count(x => mine.Contains(x.ToLowerInvariant())) / categories.Count);
        return Math.Min(100, score);
    }

    private object CampaignDto(Campaign c, Creator me, Dictionary<Guid, Location> locations, Dictionary<Guid, VenueStats> stats, int taken, bool saved = false)
    {
        var cfg = ParseJson(c.ConfigJson);
        var biz = c.Business;

        Location? loc = null;
        var firstId = Strings(cfg, "locationIds").FirstOrDefault();
        if (Guid.TryParse(firstId, out var lid)) locations.TryGetValue(lid, out loc);
        loc ??= locations.Values.FirstOrDefault(l => l.BusinessId == c.BusinessId && l.IsPrimary)
                ?? locations.Values.FirstOrDefault(l => l.BusinessId == c.BusinessId);

        string opens = "09:00", closes = "23:00"; var openToday = true;
        if (loc != null)
        {
            var today = DateTime.UtcNow.AddHours(4).DayOfWeek.ToString();
            foreach (var h in Items(ParseJson(loc.OpeningHoursJson is "[]" or "" ? "{}" : $"{{\"h\":{loc.OpeningHoursJson}}}"), "h"))
                if (string.Equals(Str(h, "day"), today, StringComparison.OrdinalIgnoreCase))
                {
                    opens = Str(h, "open") ?? opens; closes = Str(h, "close") ?? closes; openToday = !Flag(h, "closed");
                }
        }

        var tiers = new List<object>();
        var minFollowers = int.MaxValue;
        string? perk = null;
        var guests = 1;
        foreach (var platform in new[] { "instagram", "tiktok" })
        {
            if (!cfg.TryGetProperty(platform, out var p) || !Flag(p, "enabled")) continue;
            perk ??= Str(p, "description");
            guests = Math.Max(guests, Int(p, "peopleCovered") ?? 1);
            foreach (var t in Items(p, "tiers"))
            {
                var min = Int(t, "minFollowers") ?? 0;
                minFollowers = Math.Min(minFollowers, min);
                tiers.Add(new { platform, minFollowers = min, reward = Str(t, "offer") ?? "" });
            }
        }
        if (minFollowers == int.MaxValue) minFollowers = 0;

        var deliverables = Items(cfg, "deliverables").Select(d =>
        {
            var parts = (Str(d, "type") ?? "instagram_reel").Split('_', 2);
            return new { platform = parts[0], type = parts.Length > 1 ? parts[1] : "reel", count = Int(d, "count") ?? 1, note = Str(d, "notes") };
        }).ToList();

        var ageText = Str(cfg, "ageRestriction") ?? "";
        var minAge = int.TryParse(Regex.Match(ageText, "\\d+").Value, out var a) ? a : 18;
        var notice = Int(cfg, "noticeDays") ?? 0;
        var categories = Strings(cfg, "categories");
        var requirements = new List<string>();
        if (Flag(cfg, "mustVisit")) requirements.Add("Visit the venue in person");
        if (Flag(cfg, "requirePhone")) requirements.Add("Share a phone number");
        var dietary = Strings(cfg, "dietary");
        if (dietary.Count > 0) requirements.Add($"Food is {string.Join(", ", dietary)}");

        stats.TryGetValue(c.BusinessId, out var vs);
        return new
        {
            c.Id, c.Name, c.Details, status = c.Status.ToString(), type = c.Type.ToString(), c.OfferSummary,
            coverUrl = c.CoverUrl, c.CreatorsNeeded, spotsTaken = taken, c.StartDate, c.EndDate, c.ApplicationDeadline, postedAt = c.PublishedAt,
            perk = string.IsNullOrWhiteSpace(perk) ? c.OfferSummary : perk,
            guestsAllowed = guests, tagHandle = Strings(cfg, "handles").FirstOrDefault(),
            daysLabel = DaysLabel(Strings(cfg, "availableDays")),
            bookAheadLabel = notice <= 0 ? "Same day" : $"At least {notice} day{(notice == 1 ? "" : "s")}",
            minAge, autoApprove = Str(cfg, "approval") == "auto", categories, requirements, minFollowers,
            deliverables, tiers, saved,
            matchScore = MatchScore(me, minFollowers, categories),
            venue = new
            {
                id = biz.Id, name = biz.Name, category = biz.Category ?? "", about = biz.About, logoUrl = biz.LogoUrl,
                address = loc?.Address ?? "", city = loc?.City ?? "Baku", district = loc?.Name is { } n && n.StartsWith(biz.Name) && n.Length > biz.Name.Length ? n[biz.Name.Length..].Trim() : (loc?.City ?? "Baku"),
                opensAt = opens, closesAt = closes, openToday, rating = vs?.Rating ?? 0, collabs = vs?.Collabs ?? 0,
            },
        };
    }

    private IQueryable<Campaign> LiveCampaigns() => Db.Campaigns.Include(c => c.Business)
        .Where(c => c.Status == CampaignStatus.Active || c.Status == CampaignStatus.Scheduled);

    [HttpGet("campaigns")]
    public async Task<IActionResult> Campaigns([FromQuery] string? q, [FromQuery] string? categories, [FromQuery] string? types, [FromQuery] string? district, [FromQuery] bool matchesOnly = false)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var blocked = await Db.BlockedVenues.Where(x => x.CreatorId == me.Id).Select(x => x.BusinessId).ToListAsync();
        var query = LiveCampaigns().Where(c => !blocked.Contains(c.BusinessId));
        if (!string.IsNullOrWhiteSpace(q))
            query = query.Where(c => EF.Functions.ILike(c.Name, $"%{q}%") || EF.Functions.ILike(c.Business.Name, $"%{q}%") || (c.OfferSummary != null && EF.Functions.ILike(c.OfferSummary, $"%{q}%")));
        var typeSet = (types ?? "").Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select(t => Enum.TryParse<CampaignType>(t, true, out var ct) ? (CampaignType?)ct : null).Where(t => t != null).Select(t => t!.Value).ToList();
        if (typeSet.Count > 0) query = query.Where(c => typeSet.Contains(c.Type));

        var list = await query.OrderByDescending(c => c.PublishedAt ?? c.CreatedAt).ToListAsync();
        var result = await ShapeAsync(list, me);

        var cats = (categories ?? "").Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Select(x => x.ToLowerInvariant()).ToHashSet();
        IEnumerable<(Campaign c, dynamic dto)> rows = result;
        if (cats.Count > 0) rows = rows.Where(r => ((IEnumerable<string>)r.dto.categories).Any(x => cats.Contains(x.ToLowerInvariant())));
        if (!string.IsNullOrWhiteSpace(district)) rows = rows.Where(r => string.Equals((string)r.dto.venue.district, district, StringComparison.OrdinalIgnoreCase) || ((string)r.dto.venue.address).Contains(district, StringComparison.OrdinalIgnoreCase));
        if (matchesOnly) rows = rows.Where(r => (int)r.dto.matchScore >= 80);
        return Ok(rows.Select(r => (object)r.dto));
    }

    private async Task<List<(Campaign c, dynamic dto)>> ShapeAsync(List<Campaign> list, Creator me)
    {
        var bizIds = list.Select(c => c.BusinessId).Distinct().ToList();
        var locations = await Db.Locations.Where(l => bizIds.Contains(l.BusinessId)).ToDictionaryAsync(l => l.Id);
        var stats = await VenueStatsAsync(bizIds);
        var ids = list.Select(c => c.Id).ToList();
        var taken = await Db.Bookings.Where(b => ids.Contains(b.CampaignId) && TakingASpot.Contains(b.Status))
            .GroupBy(b => b.CampaignId).Select(g => new { g.Key, n = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.n);
        return list.Select(c => (c, (dynamic)CampaignDto(c, me, locations, stats, taken.GetValueOrDefault(c.Id)))).ToList();
    }

    [HttpGet("campaigns/{id:guid}")]
    public async Task<IActionResult> CampaignDetail(Guid id)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var c = await Db.Campaigns.Include(x => x.Business).FirstOrDefaultAsync(x => x.Id == id && (x.Status == CampaignStatus.Active || x.Status == CampaignStatus.Scheduled || x.Bookings.Any(b => b.CreatorId == me.Id)));
        if (c == null) return NotFound();
        var shaped = await ShapeAsync([c], me);
        return Ok((object)shaped[0].dto);
    }

    // ------------------------------------------------------------- bookings

    private static BookingEvent Event(Booking b, string kind, string title, string? subtitle = null)
    {
        var e = new BookingEvent { BookingId = b.Id, Kind = kind, Title = title, Subtitle = subtitle, At = DateTime.UtcNow };
        b.Events.Add(e);
        return e;
    }

    private IQueryable<Booking> MyBookings(Guid creatorId) => Db.Bookings
        .Include(b => b.Campaign).ThenInclude(c => c.Business)
        .Include(b => b.Content).Include(b => b.Events)
        .Where(b => b.CreatorId == creatorId);

    private async Task ExpireAsync(Guid creatorId) =>
        await Db.Bookings.Where(x => x.CreatorId == creatorId && x.Status == BookingStatus.Applied && x.ExpiresAt < DateTime.UtcNow)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.Status, BookingStatus.Expired).SetProperty(x => x.ClosedAt, x => x.ExpiresAt));

    private async Task<List<object>> BookingDtosAsync(List<Booking> list, Creator me)
    {
        var campaigns = list.Select(b => b.Campaign).DistinctBy(c => c.Id).ToList();
        var bizIds = campaigns.Select(c => c.BusinessId).Distinct().ToList();
        var locations = await Db.Locations.Where(l => bizIds.Contains(l.BusinessId)).ToDictionaryAsync(l => l.Id);
        var stats = await VenueStatsAsync(bizIds);
        var ids = campaigns.Select(c => c.Id).ToList();
        var taken = await Db.Bookings.Where(b => ids.Contains(b.CampaignId) && TakingASpot.Contains(b.Status))
            .GroupBy(b => b.CampaignId).Select(g => new { g.Key, n = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.n);
        return list.Select(b => (object)new
        {
            b.Id, status = b.Status.ToString(), b.AppliedAt, b.Message, b.ProposalNote, b.VisitAt, b.Guests, b.ExpiresAt, b.ContentDueAt,
            b.DeclineReason, cancelReason = b.CancelReason, cancelledBy = b.CancelledBy, b.NeedsConfirmation, b.Invited, b.InviteNote,
            rating = b.CreatorRating, feedback = b.CreatorFeedback,
            suggestedSlots = ParseJson(b.SuggestedSlotsJson), proposedSlots = ParseJson(b.ProposedSlotsJson),
            campaign = CampaignDto(b.Campaign, me, locations, stats, taken.GetValueOrDefault(b.CampaignId)),
            content = b.Content.OrderBy(x => x.PostedAt).Select(x => ContentDto(x, b)),
            events = b.Events.OrderBy(e => e.At).Select(e => new { e.Kind, e.Title, e.Subtitle, e.At }),
        }).ToList();
    }

    private static object ContentDto(ContentItem x, Booking b) => new
    {
        x.Id, x.BookingId, type = x.Type.ToString(), platform = x.Platform.ToString(), x.ThumbnailUrl, x.MediaUrl, x.Url,
        x.Views, x.Reach, x.Likes, x.Comments, x.Saves, x.Shares, approved = x.Approved, x.PostedAt,
        campaignName = b.Campaign.Name, venueName = b.Campaign.Business.Name,
    };

    private async Task<object?> OneBookingAsync(Guid id, Creator me)
    {
        var b = await MyBookings(me.Id).FirstOrDefaultAsync(x => x.Id == id);
        return b == null ? null : (await BookingDtosAsync([b], me))[0];
    }

    [HttpGet("bookings")]
    public async Task<IActionResult> Bookings()
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        await ExpireAsync(me.Id);
        var list = await MyBookings(me.Id).OrderByDescending(b => b.AppliedAt).ToListAsync();
        return Ok(await BookingDtosAsync(list, me));
    }

    [HttpPost("bookings")]
    public async Task<IActionResult> Apply(CreatorApplyRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var c = await Db.Campaigns.Include(x => x.Business).Include(x => x.Bookings).FirstOrDefaultAsync(x => x.Id == req.CampaignId);
        if (c == null || c.Status is not (CampaignStatus.Active or CampaignStatus.Scheduled)) return NotFound(new { message = "This campaign is no longer open" });
        if (c.ApplicationDeadline < DateTime.UtcNow) return BadRequest(new { message = "Applications for this campaign have closed" });
        if (await Db.BlockedCreators.AnyAsync(x => x.BusinessId == c.BusinessId && x.CreatorId == me.Id))
            return BadRequest(new { message = "This venue isn't taking applications from you" });
        if (c.Bookings.Any(x => x.CreatorId == me.Id && (x.Status == BookingStatus.Applied || TakingASpot.Contains(x.Status) && x.Status != BookingStatus.Completed)))
            return Conflict(new { message = "You already have an open booking for this campaign" });
        if (c.Bookings.Count(x => TakingASpot.Contains(x.Status)) >= c.CreatorsNeeded) return BadRequest(new { message = "All spots are taken" });

        var slots = (req.Slots ?? []).Select(s => DateTime.SpecifyKind(s, DateTimeKind.Utc)).OrderBy(s => s).Take(4).ToList();
        if (slots.Count == 0) return BadRequest(new { message = "Pick at least one time" });
        if (slots.Any(s => s < DateTime.UtcNow)) return BadRequest(new { message = "Pick times in the future" });

        var auto = Str(ParseJson(c.ConfigJson), "approval") == "auto";
        var b = new Booking
        {
            CampaignId = c.Id, CreatorId = me.Id, Message = req.Message, Guests = Math.Clamp(req.Guests ?? 1, 1, 6),
            SuggestedSlotsJson = ToJson(slots), AppliedAt = DateTime.UtcNow, ExpiresAt = DateTime.UtcNow.AddDays(6),
        };
        Event(b, "applied", $"Applied for {c.Name}", $"By @{me.Handle}");
        if (auto)
        {
            b.Status = BookingStatus.Upcoming; b.VisitAt = slots[0]; b.AcceptedAt = DateTime.UtcNow; b.NeedsConfirmation = true;
            Event(b, "autoapproved", "Booking auto-approved", $"For {slots[0]:dddd d MMM, HH:mm} · WeCollab (automated)");
        }
        Db.Bookings.Add(b);
        await Db.SaveChangesAsync();
        return Ok(await OneBookingAsync(b.Id, me));
    }

    [HttpPost("bookings/{id:guid}/accept-slot")]
    public async Task<IActionResult> AcceptSlot(Guid id, CreatorSlotRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var b = await Db.Bookings.Include(x => x.Events).FirstOrDefaultAsync(x => x.Id == id && x.CreatorId == me.Id);
        if (b == null) return NotFound();
        var proposed = FromJson<List<DateTime>>(b.ProposedSlotsJson) ?? [];
        if (b.Status is not (BookingStatus.Applied or BookingStatus.Upcoming) || proposed.Count == 0)
            return BadRequest(new { message = "There are no proposed times to accept" });
        var slot = proposed.Cast<DateTime?>().FirstOrDefault(s => Math.Abs((s!.Value - req.Slot.ToUniversalTime()).TotalMinutes) < 1);
        if (slot == null) return BadRequest(new { message = "That time isn't one of the proposed options" });
        b.VisitAt = DateTime.SpecifyKind(slot.Value, DateTimeKind.Utc);
        b.ProposedSlotsJson = "[]";
        b.Status = BookingStatus.Upcoming;
        b.AcceptedAt ??= DateTime.UtcNow;
        b.NeedsConfirmation = false;
        Event(b, "creator-slot", $"@{me.Handle} accepted a time", $"For {b.VisitAt:dddd d MMM, HH:mm}");
        await Db.SaveChangesAsync();
        return Ok(await OneBookingAsync(id, me));
    }

    [HttpPost("bookings/{id:guid}/withdraw")]
    public async Task<IActionResult> Withdraw(Guid id, CreatorWithdrawRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var b = await Db.Bookings.Include(x => x.Events).FirstOrDefaultAsync(x => x.Id == id && x.CreatorId == me.Id);
        if (b == null) return NotFound();
        if (b.Status is not (BookingStatus.Applied or BookingStatus.Upcoming)) return BadRequest(new { message = "This booking can't be withdrawn any more" });
        b.Status = BookingStatus.Cancelled;
        b.CancelledBy = "creator";
        b.CancelReason = string.IsNullOrWhiteSpace(req.Reason) ? "Withdrawn by creator" : req.Reason.Trim();
        b.ClosedAt = DateTime.UtcNow;
        b.NeedsConfirmation = false;
        b.ProposedSlotsJson = "[]";
        Event(b, "cancelled", "Booking cancelled", b.CancelReason);
        await Db.SaveChangesAsync();
        return Ok(await OneBookingAsync(id, me));
    }

    [HttpPost("bookings/{id:guid}/content")]
    public async Task<IActionResult> SubmitContent(Guid id, CreatorContentRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var b = await Db.Bookings.Include(x => x.Campaign).Include(x => x.Content).Include(x => x.Events).FirstOrDefaultAsync(x => x.Id == id && x.CreatorId == me.Id);
        if (b == null) return NotFound();
        if (b.Status is not (BookingStatus.Upcoming or BookingStatus.InProgress)) return BadRequest(new { message = "You can submit content once your visit is booked" });
        if (string.IsNullOrWhiteSpace(req.Url)) return BadRequest(new { message = "Paste the link to your post" });
        if (!Enum.TryParse<ContentType>(req.Type, true, out var type)) type = ContentType.Reel;
        if (!Enum.TryParse<Platform>(req.Platform, true, out var platform)) platform = Platform.Instagram;
        var item = new ContentItem { BookingId = b.Id, Type = type, Platform = platform, Url = req.Url.Trim(), ThumbnailUrl = req.ThumbnailUrl, PostedAt = DateTime.UtcNow, Approved = true };
        Db.ContentItems.Add(item);
        Event(b, "creator-content", $"@{me.Handle} submitted a {type}", req.Url.Trim());
        var required = Items(ParseJson(b.Campaign.ConfigJson), "deliverables").Sum(d => Int(d, "count") ?? 1);
        if (b.Content.Count + 1 >= Math.Max(1, required))
        {
            b.Status = BookingStatus.Completed; b.CompletedAt = DateTime.UtcNow; b.VisitedAt ??= b.VisitAt;
            Event(b, "creator-done", "All deliverables submitted", $"{b.Content.Count + 1} pieces of content");
        }
        else if (b.Status == BookingStatus.Upcoming)
        {
            b.Status = BookingStatus.InProgress; b.VisitedAt ??= DateTime.UtcNow; b.ContentDueAt ??= DateTime.UtcNow.AddDays(7);
        }
        await Db.SaveChangesAsync();
        return Ok(await OneBookingAsync(id, me));
    }

    [HttpPost("bookings/{id:guid}/rating")]
    public async Task<IActionResult> Rate(Guid id, CreatorRatingRequest req)
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var b = await Db.Bookings.FirstOrDefaultAsync(x => x.Id == id && x.CreatorId == me.Id);
        if (b == null) return NotFound();
        if (b.Status is not (BookingStatus.Completed or BookingStatus.Archived)) return BadRequest(new { message = "You can rate a venue once the collab is complete" });
        if (req.Rating is < 1 or > 5) return BadRequest(new { message = "Rate the venue from 1 to 5 stars" });
        b.CreatorRating = req.Rating;
        b.CreatorFeedback = req.Feedback;
        b.CreatorFeedbackAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(await OneBookingAsync(id, me));
    }

    // -------------------------------------------------------------- content

    [HttpGet("content")]
    public async Task<IActionResult> Content()
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        var rows = await Db.ContentItems.Include(x => x.Booking).ThenInclude(b => b.Campaign).ThenInclude(c => c.Business)
            .Where(x => x.Booking.CreatorId == me.Id).OrderByDescending(x => x.PostedAt).ToListAsync();
        return Ok(rows.Select(x => ContentDto(x, x.Booking)));
    }

    // -------------------------------------------------------- notifications

    /// <summary>
    /// The inbox is derived from what happened on the creator's bookings, so it needs no table of its own.
    /// Read state is kept on the device.
    /// </summary>
    [HttpGet("notifications")]
    public async Task<IActionResult> Notifications()
    {
        var me = await CurrentCreatorAsync();
        if (me == null) return NotACreator();
        await ExpireAsync(me.Id);
        var bookings = await MyBookings(me.Id).ToListAsync();
        var items = new List<(DateTime at, object dto)>();
        foreach (var b in bookings)
        {
            var venue = b.Campaign.Business.Name;
            if (b.Invited && b.Status == BookingStatus.Applied)
                items.Add((b.AppliedAt, new { id = $"invite-{b.Id}", kind = "invited", venueName = venue, title = $"invited you to {b.Campaign.Name}", at = b.AppliedAt, body = b.InviteNote, actionLabel = "View invite", bookingId = b.Id, campaignId = b.CampaignId }));
            foreach (var e in b.Events)
            {
                var m = e.Kind switch
                {
                    "booked" or "autoapproved" => ("accepted", "accepted your application", (string?)null),
                    "confirmed" => ("accepted", "confirmed your visit", null),
                    "proposed" => ("newTimes", "suggested new times", "Pick a time"),
                    "rescheduled" => ("changeRequested", "moved your visit", "View booking"),
                    "declined" => ("declined", "declined your application", null),
                    "cancelled" when b.CancelledBy != "creator" => ("declined", "cancelled your booking", null),
                    "content" => ("contentFound", "saw your content", null),
                    "completed" => ("rated", "completed your collab", null),
                    _ => default,
                };
                if (m.Item1 == null) continue;
                items.Add((e.At, new { id = e.Id.ToString(), kind = m.Item1, venueName = venue, title = m.Item2, at = e.At, body = e.Subtitle, actionLabel = m.Item3, bookingId = b.Id, campaignId = b.CampaignId }));
            }
        }
        return Ok(items.OrderByDescending(i => i.at).Take(60).Select(i => i.dto));
    }
}
