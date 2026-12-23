namespace WeCollab.Api.Domain;

public enum UserRole { Business, Creator, Admin }
public enum CampaignStatus { Draft, Scheduled, Active, Completed }
public enum CampaignType { Paid, Barter, Hybrid }
public enum BookingStatus { Applied, Declined, Upcoming, InProgress, Completed, Archived, Cancelled, Expired, NoShow }
public enum ContentType { Reel, Story, Post, Video }
public enum Platform { Instagram, TikTok }
public enum SubscriptionStatus { Trial, Active, Cancelled, PastDue }

public class User
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Email { get; set; } = "";
    public string PasswordHash { get; set; } = "";
    public string FirstName { get; set; } = "";
    public string LastName { get; set; } = "";
    public string? Phone { get; set; }
    public string Language { get; set; } = "en";
    public string? AvatarUrl { get; set; }
    public bool ReceiveCreatorOffers { get; set; } = true;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public UserRole Role { get; set; } = UserRole.Business;
    public bool EmailVerified { get; set; }
    public string? VerificationCode { get; set; }
    public DateTime? VerificationCodeExpiresAt { get; set; }
    public string? ResetCode { get; set; }
    public DateTime? ResetCodeExpiresAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public Business? Business { get; set; }
    public List<UserLogin> Logins { get; set; } = new();
}

/// <summary>An external identity (Google, Apple, Instagram) linked to a user.</summary>
public class UserLogin
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public string Provider { get; set; } = "";
    /// <summary>Stable subject id issued by the provider.</summary>
    public string ProviderKey { get; set; } = "";
    public string? Email { get; set; }
    public string? Username { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

/// <summary>Creator reel shown on the marketing landing page.</summary>
public class LandingReel
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public int SortOrder { get; set; }
    public string Handle { get; set; } = "";
    public string? AvatarUrl { get; set; }
    public string PosterUrl { get; set; } = "";
    /// <summary>Self-hosted video (used for hover previews and as a fallback).</summary>
    public string? VideoUrl { get; set; }
    /// <summary>Public Instagram reel permalink, played through Instagram's embed player when set.</summary>
    public string? InstagramUrl { get; set; }
    public string? Venue { get; set; }
    public int Views { get; set; }
    public bool Active { get; set; } = true;
}

public class Business
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid OwnerId { get; set; }
    public User Owner { get; set; } = null!;
    public string Name { get; set; } = "";
    public string? Category { get; set; }
    public string? About { get; set; }
    public string? Website { get; set; }
    public string? Instagram { get; set; }
    public string? TikTok { get; set; }
    public string? GoogleMapsUrl { get; set; }
    public string? LogoUrl { get; set; }
    public string? CoverUrl { get; set; }
    public string? HeardFrom { get; set; }
    public string? TeamSize { get; set; }
    public string? Goals { get; set; }
    public bool OnboardingDismissed { get; set; }
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public List<Location> Locations { get; set; } = new();
    public List<Campaign> Campaigns { get; set; } = new();
    public NotificationSettings Notifications { get; set; } = new();
    public Subscription? Subscription { get; set; }
}

public class Location
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    public string Name { get; set; } = "";
    public string Address { get; set; } = "";
    public string City { get; set; } = "Baku";
    public string? Postcode { get; set; }
    public string? Email { get; set; }
    public string? Phone { get; set; }
    /// <summary>JSON array of {day,open,close,closed}.</summary>
    public string OpeningHoursJson { get; set; } = "[]";
    public double? Lat { get; set; }
    public double? Lng { get; set; }
    public bool IsPrimary { get; set; }
}

public class Creator
{
    public Guid Id { get; set; } = Guid.NewGuid();
    /// <summary>The login behind this profile, set for creators who use the mobile app.</summary>
    public Guid? UserId { get; set; }
    /// <summary>Pending, Approved or Refused. Creators from before review existed count as approved.</summary>
    public string ReviewStatus { get; set; } = "Approved";
    /// <summary>Why a profile was refused, shown to the creator.</summary>
    public string? ReviewNote { get; set; }
    public string Name { get; set; } = "";
    public string Handle { get; set; } = "";
    public string? AvatarUrl { get; set; }
    public string? Bio { get; set; }
    public string City { get; set; } = "Baku";
    public bool Verified { get; set; } = true;
    public int Followers { get; set; }
    public int Reach30d { get; set; }
    public int AvgViews { get; set; }
    public double EngagementRate { get; set; }
    public string? Instagram { get; set; }
    public string? TikTok { get; set; }
    public string Categories { get; set; } = "";
    public double MenPercent { get; set; } = 46;
    /// <summary>JSON array of {label,value} for audience age.</summary>
    public string AgeJson { get; set; } = "[]";
    /// <summary>JSON array of {label,value} for audience location.</summary>
    public string LocationJson { get; set; } = "[]";
    public int CollabsCompleted { get; set; }
    public int CollabsCancelled { get; set; }
    public int NoShows { get; set; }
    public double Rating { get; set; }
}

public class Campaign
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    public Business Business { get; set; } = null!;
    public string Name { get; set; } = "Untitled campaign";
    public string Details { get; set; } = "";
    public CampaignStatus Status { get; set; } = CampaignStatus.Draft;
    public CampaignType Type { get; set; } = CampaignType.Barter;
    /// <summary>Short offer summary shown in lists, e.g. "Dinner for two".</summary>
    public string? OfferSummary { get; set; }
    public int CreatorsNeeded { get; set; } = 2;
    public DateTime? StartDate { get; set; }
    /// <summary>Null means the campaign is ongoing.</summary>
    public DateTime? EndDate { get; set; }
    public DateTime? ApplicationDeadline { get; set; }
    public string? CoverUrl { get; set; }
    /// <summary>JSONB with the full campaign form (offers, deliverables, scheduling, approval...).</summary>
    public string ConfigJson { get; set; } = "{}";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? PublishedAt { get; set; }
    public List<Booking> Bookings { get; set; } = new();
}
public class Booking
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid CampaignId { get; set; }
    public Campaign Campaign { get; set; } = null!;
    public Guid CreatorId { get; set; }
    public Creator Creator { get; set; } = null!;
    public Guid? LocationId { get; set; }
    public Location? Location { get; set; }
    public BookingStatus Status { get; set; } = BookingStatus.Applied;
    public string? Message { get; set; }
    public DateTime AppliedAt { get; set; } = DateTime.UtcNow;
    public DateTime ExpiresAt { get; set; } = DateTime.UtcNow.AddDays(6);
    /// <summary>JSON array of ISO datetimes the creator suggested for the visit.</summary>
    public string SuggestedSlotsJson { get; set; } = "[]";
    /// <summary>JSON array of ISO datetimes the business proposed instead.</summary>
    public string ProposedSlotsJson { get; set; } = "[]";
    public string? ProposalNote { get; set; }
    public DateTime? VisitAt { get; set; }
    public int Guests { get; set; } = 1;
    public string? DeclineReason { get; set; }
    public string? DeclineNote { get; set; }
    /// <summary>True when auto-approved and the venue still has to confirm the visit.</summary>
    public bool NeedsConfirmation { get; set; }
    public string? AcceptNote { get; set; }
    public string? CancelledBy { get; set; }
    public string? CancelReason { get; set; }
    /// <summary>When the booking left the active pipeline (declined/expired/cancelled/no-show).</summary>
    public DateTime? ClosedAt { get; set; }
    public DateTime? AcceptedAt { get; set; }
    public DateTime? VisitedAt { get; set; }
    public DateTime? CompletedAt { get; set; }
    public DateTime? ContentDueAt { get; set; }
    public int? Rating { get; set; }
    public string? Feedback { get; set; }
    public string? FeedbackBy { get; set; }
    public DateTime? FeedbackAt { get; set; }
    public string CreatorFeedbackTagsJson { get; set; } = "[]";
    public string? CreatorFeedback { get; set; }
    /// <summary>1-5 stars the creator gave the venue.</summary>
    public int? CreatorRating { get; set; }
    public DateTime? CreatorFeedbackAt { get; set; }
    public string? ReportReason { get; set; }
    public string? ReportNote { get; set; }
    public bool Invited { get; set; }
    public string? InviteNote { get; set; }
    public List<ContentItem> Content { get; set; } = new();
    public List<BookingEvent> Events { get; set; } = new();
}

public class BookingEvent
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BookingId { get; set; }
    public string Kind { get; set; } = "";
    public string Title { get; set; } = "";
    public string? Subtitle { get; set; }
    public DateTime At { get; set; } = DateTime.UtcNow;
}

public class BlockedCreator
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    public Guid CreatorId { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
/// <summary>A venue a creator chose not to see campaigns from.</summary>
public class BlockedVenue
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid CreatorId { get; set; }
    public Guid BusinessId { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
public class ContentItem
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BookingId { get; set; }
    public Booking Booking { get; set; } = null!;
    public ContentType Type { get; set; } = ContentType.Reel;
    public Platform Platform { get; set; } = Platform.Instagram;
    public string? Url { get; set; }
    public string? ThumbnailUrl { get; set; }
    public string? MediaUrl { get; set; }
    public int Views { get; set; }
    public int Reach { get; set; }
    public int Likes { get; set; }
    public int Comments { get; set; }
    public int Saves { get; set; }
    public int Shares { get; set; }
    public int AvgWatchSeconds { get; set; }
    public bool Approved { get; set; } = true;
    public DateTime PostedAt { get; set; } = DateTime.UtcNow;
}

public class NotificationSettings
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    /// <summary>JSON object of notification key -> { email, push } toggles.</summary>
    public string PreferencesJson { get; set; } = "{}";
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}

public class Subscription
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    public string Plan { get; set; } = "WeCollab Business";
    public decimal Price { get; set; } = 100;
    public string Currency { get; set; } = "AZN";
    public string Interval { get; set; } = "month";
    public SubscriptionStatus Status { get; set; } = SubscriptionStatus.Active;
    public DateTime StartedAt { get; set; } = DateTime.UtcNow;
    public DateTime RenewsAt { get; set; } = DateTime.UtcNow.AddMonths(1);
    public DateTime? CancelledAt { get; set; }
    public string? CancelReason { get; set; }
    public string? CancelFeedback { get; set; }
    public string? CardBrand { get; set; } = "Visa";
    public string? CardLast4 { get; set; } = "4242";
    public string? CardExpiry { get; set; } = "08/28";
    public string? BillingEmail { get; set; }
    public string? CompanyName { get; set; }
    public string? TaxId { get; set; }
    public string? BillingAddress { get; set; }
    public List<Invoice> Invoices { get; set; } = new();
}

public class Invoice
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid SubscriptionId { get; set; }
    public string Number { get; set; } = "";
    public decimal Amount { get; set; }
    public string Status { get; set; } = "Paid";
    public DateTime IssuedAt { get; set; } = DateTime.UtcNow;
}

public class SupportTicket
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BusinessId { get; set; }
    /// <summary>Set when the ticket came from the creator app (BusinessId is then empty).</summary>
    public Guid? CreatorId { get; set; }
    public string Topic { get; set; } = "";
    public string Message { get; set; } = "";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class Lead
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Kind { get; set; } = "newsletter";
    public string Email { get; set; } = "";
    public string? Name { get; set; }
    public string? Company { get; set; }
    public string? Phone { get; set; }
    public string? Message { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class BlogPost
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Slug { get; set; } = "";
    public string Title { get; set; } = "";
    public string Excerpt { get; set; } = "";
    public string Body { get; set; } = "";
    public string Category { get; set; } = "Guides";
    public string? CoverUrl { get; set; }
    public string Author { get; set; } = "";
    public string? AuthorAvatarUrl { get; set; }
    public int ReadMinutes { get; set; } = 5;
    public bool Featured { get; set; }
    public DateTime PublishedAt { get; set; } = DateTime.UtcNow;
}
