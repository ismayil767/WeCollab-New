using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Data;

/// <summary>Seeds a demo business account plus creator marketplace data so every screen has content.</summary>
public static class Seeder
{
    public const string DemoEmail = "demo@wecollab.az";
    public const string DemoPassword = "Password123!";

    private static string J(object o) => JsonSerializer.Serialize(o, new JsonSerializerOptions(JsonSerializerDefaults.Web));

    public static async Task SeedAsync(AppDbContext db, AuthService auth)
    {
        if (!await db.BlogPosts.AnyAsync()) await SeedBlogAsync(db);
        await EnsureMediaAsync(db);
        if (await db.Users.AnyAsync(u => u.Email == DemoEmail)) { await EnsureCreatorDemoAsync(db, auth); return; }

        var now = DateTime.UtcNow;
        var rnd = new Random(42);

        // --- Creators ---
        var age = J(new[] { new { label = "18-24", value = 10.0 }, new { label = "25-34", value = 60.0 }, new { label = "35-44", value = 24.0 }, new { label = "45-54", value = 3.5 }, new { label = "55-64", value = 3.5 } });
        var loc = J(new[] { new { label = "Ganja", value = 10.0 }, new { label = "Baku", value = 60.0 }, new { label = "Sumgait", value = 24.0 }, new { label = "Other", value = 3.5 }, new { label = "Abroad", value = 3.5 } });
        Creator C(string name, string handle, int followers, int img, double er, string cats) => new()
        {
            Name = name, Handle = handle, Followers = followers, Reach30d = (int)(followers * 5.1), AvgViews = (int)(followers * 1.9),
            EngagementRate = er, AvatarUrl = $"/img/creators/{img}.jpg", Instagram = handle, TikTok = handle, Categories = cats,
            AgeJson = age, LocationJson = loc, CollabsCompleted = rnd.Next(2, 9), CollabsCancelled = rnd.Next(0, 2), Rating = 4.6,
            Bio = "Food & lifestyle creator in Baku. Brunch spots, coffee and cozy places.",
        };
        var creators = new List<Creator>
        {
            C("Narmin Haydin", "narmin_haydin", 9000, 1, 4, "Food,Lifestyle"),
            C("Aysel Guliyeva", "aysel_chick", 24000, 2, 6.2, "Lifestyle,Beauty"),
            C("Aynishan Guliyeva", "aynishan", 1500000, 3, 3.1, "Lifestyle"),
            C("Nigar Salimova", "nigar_s", 38000, 4, 5.4, "Food"),
            C("Javid Aliyev", "javid.eats", 12500, 5, 7.9, "Food"),
            C("Kanan Mammadov", "kanan.m", 18200, 6, 5.1, "Nightlife,Food"),
            C("Gunay Gasimova", "gunay.g", 7400, 7, 8.3, "Coffee,Lifestyle"),
            C("Fahrad Musayev", "fahrad.m", 26000, 8, 4.4, "Food,Travel"),
            C("Togrul Lazimov", "togrul.l", 15100, 9, 6.0, "Food"),
            C("Khatira Valiyeva", "khatira.v", 41000, 10, 5.7, "Beauty,Lifestyle"),
            C("Murad Mehdiyev", "murad.m", 11800, 11, 6.6, "Food"),
            C("Javidan Mirzayev", "javidan.m", 52000, 12, 4.9, "Travel,Food"),
        };
        db.Creators.AddRange(creators);
        var cr = creators.ToDictionary(c => c.Handle);

        // --- Demo business ---
        var user = new User { Email = DemoEmail, FirstName = "Roberto", LastName = "Ghizzoni", Phone = "+994 50 380 4565", EmailVerified = true, UpdatedAt = now.AddDays(-2) };
        user.PasswordHash = auth.Hash(user, DemoPassword);
        db.Users.Add(user);
        var biz = new Business
        {
            OwnerId = user.Id, Name = "CupCup", Category = "Café",
            About = "A cozy specialty coffee spot in Nizami, known for our pistachio latte and weekend brunch.",
            Instagram = "cupcup.baku", Website = "www.cupcup.az", GoogleMapsUrl = "https://maps.app.goo.gl/cupcup", OnboardingDismissed = true,
        };
        db.Businesses.Add(biz);
        db.NotificationSettings.Add(new NotificationSettings { BusinessId = biz.Id, PreferencesJson = Controllers.NotificationDefaults.Json, UpdatedAt = now.AddDays(-2) });

        var hours = J(new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" }
            .Select(d => new { day = d, open = "09:00", close = "23:00", closed = false }));
        var nizami = new Location { BusinessId = biz.Id, Name = "CupCup Nizami", Address = "28 Nizami street", City = "Baku", Postcode = "AZ1001", IsPrimary = true, Lat = 40.3777, Lng = 49.8399, OpeningHoursJson = hours, Email = "nizami@cupcup.az" };
        var caspian = new Location { BusinessId = biz.Id, Name = "CupCup Caspian", Address = "14 Caspian Plaza", City = "Baku", Lat = 40.3850, Lng = 49.8350, OpeningHoursJson = hours };
        var port = new Location { BusinessId = biz.Id, Name = "CupCup Port Baku", Address = "153 Neftchilar Avenue", City = "Baku", Lat = 40.3720, Lng = 49.8590, OpeningHoursJson = hours };
        db.Locations.AddRange(nizami, caspian, port);

        var sub = new Subscription { BusinessId = biz.Id, CompanyName = "CupCup MMC", TaxId = "1402938471", CardLast4 = "4477", CardExpiry = "08/28", BillingEmail = DemoEmail, StartedAt = now.AddMonths(-5), RenewsAt = now.AddDays(12) };
        db.Subscriptions.Add(sub);
        for (var i = 5; i >= 1; i--)
            db.Invoices.Add(new Invoice { SubscriptionId = sub.Id, Amount = 100, Number = $"WC-2026-{100 + i:D5}", IssuedAt = now.AddMonths(-i).AddDays(12) });

        // --- Campaigns ---
        object Cfg(string offer, int people, string[] deliverables, string[] days, bool ongoing = false) => new
        {
            media = Array.Empty<string>(),
            categories = Array.Empty<string>(), ageRestriction = "none", dietary = new[] { "Halal" }, requirePhone = false, mustVisit = true,
            instagram = new { enabled = true, description = offer, tiers = new[] { new { minFollowers = 1000, maxFollowers = 10000, guests = 1, offer = offer }, new { minFollowers = 10000, maxFollowers = 100000, guests = 2, offer = offer } }, peopleCovered = people },
            tiktok = new { enabled = false, description = "", tiers = Array.Empty<object>(), peopleCovered = people },
            deliverables = deliverables.Select(d => { var p = d.Split(':'); return new { type = p[0], count = int.Parse(p[1]), notes = "" }; }),
            handles = new[] { "@cupcup.baku" },
            ongoing, visibleBeforeStart = true, noticeDays = 2, availableDays = days,
            bookingLimit = new { enabled = true, count = 1, period = "week", notes = "" },
            approval = "manual",
            locationIds = new[] { port.Id.ToString() },
        };
        Campaign Camp(string name, CampaignType type, CampaignStatus st, string offer, int needed, int startOffset, int? endOffset, object cfg) => new()
        {
            BusinessId = biz.Id, Name = name, Type = type, Status = st, OfferSummary = offer, CreatorsNeeded = needed,
            Details = $"{offer} at CupCup. Come by, enjoy the experience and share it with your followers.",
            StartDate = now.AddDays(startOffset), EndDate = endOffset == null ? null : now.AddDays(endOffset.Value),
            ApplicationDeadline = endOffset == null ? null : now.AddDays(endOffset.Value - 1),
            ConfigJson = J(cfg), CreatedAt = now.AddDays(startOffset - 3), UpdatedAt = now.AddDays(startOffset - 1),
            PublishedAt = st == CampaignStatus.Draft ? null : now.AddDays(startOffset),
        };
        var brunch = Camp("Brunch for two", CampaignType.Barter, CampaignStatus.Active, "Brunch for two", 5, -20, 22, Cfg("Brunch for two, value 60 AZN", 2, ["instagram_reel:1", "instagram_story:2"], ["Sat", "Sun"]));
        var marriott = Camp("Dinner for two in Marriott", CampaignType.Paid, CampaignStatus.Active, "Dinner for two", 3, -10, 1, Cfg("Dinner for two up to 80 AZN", 2, ["instagram_reel:1"], ["Fri", "Sat"]));
        var cocktail = Camp("Cocktail of choice", CampaignType.Barter, CampaignStatus.Active, "Cocktail of choice", 4, -15, 3, Cfg("Any cocktail from the menu", 1, ["instagram_story:2"], ["Thu", "Fri"]));
        var aperitif = Camp("Weekend aperitif", CampaignType.Hybrid, CampaignStatus.Scheduled, "Aperitif for two", 5, 4, 40, Cfg("Aperitif for two + 50 AZN", 2, ["instagram_reel:1", "tiktok_video:1"], ["Sat"]));
        var breakfast = Camp("Breakfast for three", CampaignType.Barter, CampaignStatus.Completed, "Breakfast for three", 3, -70, -20, Cfg("Breakfast for three", 3, ["instagram_reel:1"], ["Sun"]));
        var coffee = Camp("Coffee tasting", CampaignType.Barter, CampaignStatus.Completed, "Coffee tasting", 2, -60, -30, Cfg("Coffee tasting flight", 1, ["instagram_post:1"], []));
        var draft1 = Camp("Untitled campaign", CampaignType.Barter, CampaignStatus.Draft, "", 2, 0, null, Cfg("", 2, [], []));
        var draft2 = Camp("Pistachio latte launch", CampaignType.Barter, CampaignStatus.Draft, "Pistachio latte + dessert", 3, 0, null, Cfg("Pistachio latte + dessert", 1, ["instagram_reel:1"], []));
        db.Campaigns.AddRange(brunch, marriott, cocktail, aperitif, breakfast, coffee, draft1, draft2);

        // Another venue so creators have "other collabs"
        var otherUser = new User { Email = "hello@lunaveer.az", FirstName = "Leyla", LastName = "Karimova", EmailVerified = true };
        otherUser.PasswordHash = auth.Hash(otherUser, Guid.NewGuid().ToString());
        var other = new Business { OwnerId = otherUser.Id, Name = "Lunaveer", Category = "Restaurant" };
        db.Users.Add(otherUser);
        db.Businesses.Add(other);
        var spa = new Campaign { BusinessId = other.Id, Name = "Spa day for one", Status = CampaignStatus.Completed, OfferSummary = "Spa day" };
        var sunset = new Campaign { BusinessId = other.Id, Name = "Sunset dinner", Status = CampaignStatus.Active, OfferSummary = "Sunset dinner" };
        db.Campaigns.AddRange(spa, sunset);

        // --- Bookings ---
        var bookings = new List<Booking>();
        Booking B(Campaign c, Creator who, BookingStatus st, Location? l, int appliedDaysAgo, int? visitOffsetDays = null, int expiresIn = 5)
        {
            var applied = now.AddDays(-appliedDaysAgo).Date.AddHours(22).AddMinutes(23);
            var visit = visitOffsetDays == null ? (DateTime?)null : now.Date.AddDays(visitOffsetDays.Value).AddHours(13);
            var slots = new[] { now.Date.AddDays(3).AddHours(11), now.Date.AddDays(4).AddHours(13) };
            var b = new Booking
            {
                CampaignId = c.Id, Campaign = c, CreatorId = who.Id, Creator = who, Status = st, LocationId = l?.Id,
                AppliedAt = applied, ExpiresAt = now.AddDays(expiresIn), VisitAt = visit, Guests = 2,
                SuggestedSlotsJson = J(slots), Message = "Hi! I'd love to visit and film a Reel and a couple of Stories.",
            };
            b.Events.Add(new BookingEvent { BookingId = b.Id, Kind = "applied", Title = $"Applied for {c.Name}", Subtitle = $"By @{who.Handle}", At = applied });
            if (st is BookingStatus.Upcoming or BookingStatus.InProgress or BookingStatus.Completed or BookingStatus.Archived)
            {
                b.AcceptedAt = applied.AddDays(1);
                b.Events.Add(new BookingEvent { BookingId = b.Id, Kind = "booked", Title = "Visit booked", Subtitle = visit != null ? $"For {visit:dddd d MMM, HH:mm}" : null, At = applied.AddDays(1) });
            }
            if (st is BookingStatus.InProgress or BookingStatus.Completed or BookingStatus.Archived)
            {
                b.VisitedAt = visit;
                b.ContentDueAt = visit?.AddDays(7);
                b.Events.Add(new BookingEvent { BookingId = b.Id, Kind = "arrived", Title = "Arrival confirmed", Subtitle = "Confirmed by Roberto", At = visit ?? applied.AddDays(2) });
            }
            bookings.Add(b);
            return b;
        }

        B(brunch, cr["narmin_haydin"], BookingStatus.Applied, port, 1, expiresIn: 3);
        B(brunch, cr["aysel_chick"], BookingStatus.Applied, port, 2);
        B(cocktail, cr["kanan.m"], BookingStatus.Applied, nizami, 2, expiresIn: 5);
        B(marriott, cr["javidan.m"], BookingStatus.Applied, caspian, 3, expiresIn: 1);
        B(brunch, cr["gunay.g"], BookingStatus.Applied, port, 1, expiresIn: 6);
        B(brunch, cr["togrul.l"], BookingStatus.Upcoming, port, 6, visitOffsetDays: 3);
        var inprog1 = B(brunch, cr["aysel_chick"], BookingStatus.InProgress, port, 12, visitOffsetDays: -2);
        var inprog2 = B(cocktail, cr["javid.eats"], BookingStatus.InProgress, nizami, 10, visitOffsetDays: -3);
        var done1 = B(brunch, cr["nigar_s"], BookingStatus.Completed, port, 30, visitOffsetDays: -25);
        var done2 = B(breakfast, cr["fahrad.m"], BookingStatus.Completed, nizami, 50, visitOffsetDays: -45);
        var done3 = B(coffee, cr["khatira.v"], BookingStatus.Completed, caspian, 55, visitOffsetDays: -40);
        var done4 = B(breakfast, cr["murad.m"], BookingStatus.Completed, nizami, 48, visitOffsetDays: -42);
        var arch = B(coffee, cr["narmin_haydin"], BookingStatus.Archived, caspian, 58, visitOffsetDays: -50);
        var declined = B(marriott, cr["aynishan"], BookingStatus.Declined, caspian, 9);
        declined.DeclineReason = "Not quite our style, but thank you!";
        declined.ClosedAt = now.AddDays(-8);
        var toConfirm = B(brunch, cr["murad.m"], BookingStatus.Upcoming, port, 4, visitOffsetDays: 5);
        toConfirm.NeedsConfirmation = true;
        toConfirm.SuggestedSlotsJson = J(new[] { now.Date.AddDays(5).AddHours(10), now.Date.AddDays(5).AddHours(13), now.Date.AddDays(6).AddHours(10), now.Date.AddDays(6).AddHours(13) });
        toConfirm.Events.Clear();
        toConfirm.Events.Add(new BookingEvent { BookingId = toConfirm.Id, Kind = "applied", Title = "Applied for Brunch for two", Subtitle = "@murad.m", At = now.AddDays(-4) });
        toConfirm.Events.Add(new BookingEvent { BookingId = toConfirm.Id, Kind = "autoapproved", Title = "Booking auto-approved", Subtitle = $"For {now.Date.AddDays(5).AddHours(13):dddd d MMM, HH:mm} · WeCollab (automated)", At = now.AddDays(-4).AddMinutes(7) });
        var noShow = B(cocktail, cr["fahrad.m"], BookingStatus.NoShow, caspian, 20, visitOffsetDays: -14);
        noShow.ReportReason = "No-show"; noShow.ClosedAt = now.AddDays(-14);
        var byCreator = B(coffee, cr["nigar_s"], BookingStatus.Cancelled, port, 25, visitOffsetDays: -18);
        byCreator.CancelledBy = "creator"; byCreator.CancelReason = "Dates no longer work"; byCreator.ClosedAt = now.AddDays(-18);
        var byVenue = B(cocktail, cr["kanan.m"], BookingStatus.Cancelled, caspian, 30, visitOffsetDays: -26);
        byVenue.CancelledBy = "venue"; byVenue.CancelReason = "Fully booked that day"; byVenue.ClosedAt = now.AddDays(-26);
        var expired = B(marriott, cr["khatira.v"], BookingStatus.Expired, caspian, 16);
        expired.ExpiresAt = now.AddDays(-9); expired.ClosedAt = expired.ExpiresAt;
        var unrated = B(cocktail, cr["gunay.g"], BookingStatus.Completed, nizami, 22, visitOffsetDays: -16);
        // history with other venue
        var oth1 = B(spa, cr["narmin_haydin"], BookingStatus.Completed, null, 70, visitOffsetDays: -60);
        var oth2 = B(sunset, cr["narmin_haydin"], BookingStatus.InProgress, null, 8, visitOffsetDays: -1);

        foreach (var d in new[] { done1, done2, done3, done4, arch, oth1 })
        {
            d.CompletedAt = d.VisitAt?.AddDays(4);
            d.Rating = 4;
            d.Feedback = "Great energy and lovely content. The Reel came out beautifully, Stories were a couple days late unfortunately.";
            d.FeedbackBy = "Rashad";
            d.FeedbackAt = d.CompletedAt;
            d.CreatorFeedbackTagsJson = J(new[] { "Friendly staff", "Good light for filming", "Would come back" });
            d.CreatorFeedback = "Loved the pancakes and the light by the window. The staff were super kind and helped me find the best spot to film. Would come back for sure!";
            d.CreatorFeedbackAt = d.CompletedAt;
            d.Events.Add(new BookingEvent { BookingId = d.Id, Kind = "content", Title = "Content delivered", Subtitle = "1 Reel and 2 Stories", At = d.VisitAt!.Value.AddDays(2) });
            d.Events.Add(new BookingEvent { BookingId = d.Id, Kind = "completed", Title = "Collab completed", Subtitle = $"Visit on {d.VisitAt:ddd d MMM} · 1 Reel and 2 Stories delivered", At = d.CompletedAt!.Value });
        }
        unrated.CompletedAt = unrated.VisitAt?.AddDays(3);
        unrated.CreatorFeedback = "Great cocktails, a bit loud on Saturday";
        unrated.CreatorFeedbackTagsJson = J(new[] { "Great drinks" });
        unrated.CreatorFeedbackAt = unrated.CompletedAt;
        db.Bookings.AddRange(bookings);

        // --- Content ---
        var thumbs = Enumerable.Range(1, 10).Select(i => $"/img/content/{i}.jpg").ToArray();
        var t = 0;
        void Content(Booking b, ContentType type, Platform p, int views, int daysAgo)
        {
            var f = 0.7 + rnd.NextDouble() * 0.7;
            var item = new ContentItem
            {
                BookingId = b.Id, Type = type, Platform = p, Views = views, Reach = (int)(views * 0.84),
                Likes = (int)(views * 0.055 * f), Comments = (int)(views * 0.005 * f), Saves = (int)(views * 0.004 * f), Shares = (int)(views * 0.005 * f),
                AvgWatchSeconds = type == ContentType.Story ? 0 : 8, ThumbnailUrl = thumbs[t++ % thumbs.Length],
                Url = p == Platform.Instagram ? $"https://instagram.com/{b.Creator.Handle}" : $"https://tiktok.com/@{b.Creator.Handle}",
                PostedAt = now.AddDays(-daysAgo),
            };
            db.ContentItems.Add(item);
        }
        Content(done1, ContentType.Reel, Platform.Instagram, 2500, 22);
        Content(done1, ContentType.Story, Platform.Instagram, 9300, 21);
        Content(done1, ContentType.Story, Platform.Instagram, 13000, 21);
        Content(done2, ContentType.Post, Platform.Instagram, 1200, 26);
        Content(done2, ContentType.Reel, Platform.Instagram, 834, 27);
        Content(done3, ContentType.Video, Platform.TikTok, 21300, 18);
        Content(done4, ContentType.Reel, Platform.Instagram, 14500, 12);
        Content(inprog1, ContentType.Reel, Platform.Instagram, 6200, 1);
        Content(inprog1, ContentType.Story, Platform.Instagram, 3100, 1);
        Content(inprog2, ContentType.Story, Platform.Instagram, 4100, 2);
        Content(arch, ContentType.Reel, Platform.Instagram, 5200, 45);
        Content(oth1, ContentType.Reel, Platform.Instagram, 13000, 55);
        Content(oth2, ContentType.Video, Platform.TikTok, 13000, 1);
        Content(unrated, ContentType.Reel, Platform.Instagram, 8800, 14);
        Content(done2, ContentType.Reel, Platform.Instagram, 24000, 38);
        Content(done3, ContentType.Story, Platform.Instagram, 19000, 44);
        Content(done4, ContentType.Video, Platform.TikTok, 16500, 52);

        await db.SaveChangesAsync();
        await EnsureMediaAsync(db);
        await EnsureCreatorDemoAsync(db, auth);
    }

    public const string CreatorDemoEmail = "aysel@mail.com";
    public const string CreatorDemoPassword = "wecollab";

    /// <summary>
    /// A login for the creator mobile app, attached to an existing seeded creator so the demo has real bookings and
    /// content. Idempotent, so databases seeded before the mobile app existed get it too.
    /// </summary>
    private static async Task EnsureCreatorDemoAsync(AppDbContext db, AuthService auth)
    {
        if (await db.Users.AnyAsync(u => u.Email == CreatorDemoEmail)) return;
        var creator = await db.Creators.FirstOrDefaultAsync(c => c.Handle == "aysel_chick" && c.UserId == null);
        if (creator == null) return;

        var user = new User { Email = CreatorDemoEmail, FirstName = "Aysel", LastName = "Guliyeva", Role = UserRole.Creator, EmailVerified = true };
        user.PasswordHash = auth.Hash(user, CreatorDemoPassword);
        db.Users.Add(user);
        creator.UserId = user.Id;

        // One venue-proposed visit for the creator to answer, so the Inbox has something to act on.
        var campaign = await db.Campaigns.FirstOrDefaultAsync(c => c.Name == "Cocktail of choice" && c.Status == CampaignStatus.Active);
        if (campaign != null && !await db.Bookings.AnyAsync(b => b.CampaignId == campaign.Id && b.CreatorId == creator.Id))
        {
            var now = DateTime.UtcNow;
            var slots = new[] { now.Date.AddDays(4).AddHours(15), now.Date.AddDays(5).AddHours(18) };
            var b = new Booking
            {
                CampaignId = campaign.Id, CreatorId = creator.Id, Status = BookingStatus.Upcoming, Guests = 1,
                AppliedAt = now.AddDays(-2), ExpiresAt = now.AddDays(4), AcceptedAt = now.AddDays(-1), VisitAt = slots[0],
                SuggestedSlotsJson = J(new[] { now.Date.AddDays(3).AddHours(11) }), ProposedSlotsJson = J(slots),
                ProposalNote = "That evening is fully booked. Could one of these work instead?",
                Message = "Hi! I'd love to try the cocktails and film a couple of Stories.",
            };
            b.Events.Add(new BookingEvent { BookingId = b.Id, Kind = "applied", Title = "Applied for Cocktail of choice", Subtitle = $"By @{creator.Handle}", At = b.AppliedAt });
            b.Events.Add(new BookingEvent { BookingId = b.Id, Kind = "proposed", Title = "New dates proposed", Subtitle = string.Join(" or ", slots.Select(s => s.ToString("ddd d MMM, HH:mm"))), At = b.AcceptedAt!.Value });
            db.Bookings.Add(b);
        }
        await db.SaveChangesAsync();
    }

    /// <summary>Landing reels and playable media for content items; idempotent so existing databases get them too.</summary>
    private static async Task EnsureMediaAsync(AppDbContext db)
    {
        if (!await db.LandingReels.AnyAsync())
        {
            var venues = new[] { "CupCup", "Bluebake", "CupCup", "Frambue", "Paris Bistro", "CupCup", "Lunaveer" };
            var views = new[] { 12400, 11900, 34500, 52100, 18700, 9800, 21300 };
            for (var i = 1; i <= 7; i++)
                db.LandingReels.Add(new LandingReel
                {
                    SortOrder = i, Handle = "leyla.cafe", AvatarUrl = "/img/creators/3.jpg", PosterUrl = $"/video/reel-{i}.jpg",
                    VideoUrl = $"/video/reel-{i}.mp4", Venue = venues[i - 1], Views = views[i - 1],
                });
        }
        var items = await db.ContentItems.Where(c => c.MediaUrl == null && (c.Type == ContentType.Reel || c.Type == ContentType.Video || c.Type == ContentType.Story)).ToListAsync();
        for (var i = 0; i < items.Count; i++) items[i].MediaUrl = $"/video/content-{i % 10 + 1}.mp4";
        await db.SaveChangesAsync();
    }

    private static async Task SeedBlogAsync(AppDbContext db)
    {
        var body = """
            ## Start with one clear offer

            Creators respond to concrete offers. "Dinner for two up to 80 AZN" gets applications; "a free meal" doesn't. Pick one signature experience and describe it like a menu item.

            ## Ask for content you'll actually reuse

            One Reel and two Stories is the sweet spot for most cafés. Ask creators to tag your handle and mention the dish by name so the content works on your own channels too.

            ## Pick creators by engagement, not followers

            A creator with 8k engaged local followers will bring more visits than one with 200k scattered across the world. WeCollab shows you engagement and audience location for every applicant.

            ## Make the visit easy

            Reserve a table with good light, brief your staff, and keep the experience exactly as described. Happy creators make better content — and come back.

            ## Track what worked

            After 30 days, look at reach, saves and shares. Saves and shares are the best signal of visit intent. Double down on the formats that performed.
            """;
        var now = DateTime.UtcNow;
        db.BlogPosts.AddRange(
            new BlogPost { Slug = "first-10-reels-without-an-agency", Title = "How to get your first 10 Reels without paying an agency", Excerpt = "A simple playbook for cafés and restaurants trading a meal for content.", Category = "Guides", Featured = true, CoverUrl = "/img/blog/1.jpg", Author = "Narmin M.", AuthorAvatarUrl = "/img/creators/3.jpg", ReadMinutes = 6, PublishedAt = now.AddDays(-3), Body = body },
            new BlogPost { Slug = "what-creators-look-for-in-offers", Title = "What do creators actually look for in your offers?", Excerpt = "We asked 120 Baku creators what makes them apply.", Category = "Guides", CoverUrl = "/img/blog/2.jpg", Author = "Narmin M.", AuthorAvatarUrl = "/img/creators/3.jpg", ReadMinutes = 5, PublishedAt = now.AddDays(-5), Body = body },
            new BlogPost { Slug = "barter-or-paid-posts", Title = "Barter or paid posts: which one works for small venues?", Excerpt = "The trade-offs between barter, paid and hybrid deals.", Category = "Tech", CoverUrl = "/img/blog/3.jpg", Author = "Farhad M.", AuthorAvatarUrl = "/img/creators/8.jpg", ReadMinutes = 4, PublishedAt = now.AddDays(-8), Body = body },
            new BlogPost { Slug = "baku-spots-that-grew-on-instagram", Title = "Five Baku spots that grew on Instagram with local creators", Excerpt = "Real numbers from venues that ran creator campaigns.", Category = "Tech", CoverUrl = "/img/blog/4.jpg", Author = "Khatira V.", AuthorAvatarUrl = "/img/creators/10.jpg", ReadMinutes = 7, PublishedAt = now.AddDays(-12), Body = body },
            new BlogPost { Slug = "followers-vs-engagement", Title = "Followers vs. engagement: how to pick the right creator", Excerpt = "Why a smaller, engaged audience usually wins.", Category = "Tech", CoverUrl = "/img/blog/5.jpg", Author = "Javidan S.", AuthorAvatarUrl = "/img/creators/12.jpg", ReadMinutes = 5, PublishedAt = now.AddDays(-15), Body = body },
            new BlogPost { Slug = "brief-your-staff-for-creator-visits", Title = "How to brief your staff for creator visits", Excerpt = "A one-page checklist to make every visit smooth.", Category = "Guides", CoverUrl = "/img/blog/6.jpg", Author = "Narmin M.", AuthorAvatarUrl = "/img/creators/3.jpg", ReadMinutes = 3, PublishedAt = now.AddDays(-20), Body = body }
        );
        await db.SaveChangesAsync();
    }
}
