using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<Business> Businesses => Set<Business>();
    public DbSet<Location> Locations => Set<Location>();
    public DbSet<Creator> Creators => Set<Creator>();
    public DbSet<Campaign> Campaigns => Set<Campaign>();
    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<ContentItem> ContentItems => Set<ContentItem>();
    public DbSet<NotificationSettings> NotificationSettings => Set<NotificationSettings>();
    public DbSet<Subscription> Subscriptions => Set<Subscription>();
    public DbSet<Invoice> Invoices => Set<Invoice>();
    public DbSet<SupportTicket> SupportTickets => Set<SupportTicket>();
    public DbSet<Lead> Leads => Set<Lead>();
    public DbSet<BlogPost> BlogPosts => Set<BlogPost>();
    public DbSet<BookingEvent> BookingEvents => Set<BookingEvent>();
    public DbSet<BlockedCreator> BlockedCreators => Set<BlockedCreator>();
    public DbSet<BlockedVenue> BlockedVenues => Set<BlockedVenue>();
    public DbSet<UserLogin> UserLogins => Set<UserLogin>();
    public DbSet<LandingReel> LandingReels => Set<LandingReel>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<User>().HasIndex(u => u.Email).IsUnique();
        b.Entity<User>().HasMany(u => u.Logins).WithOne().HasForeignKey(l => l.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<UserLogin>().HasIndex(l => new { l.Provider, l.ProviderKey }).IsUnique();
        b.Entity<UserLogin>().HasIndex(l => new { l.UserId, l.Provider }).IsUnique();
        b.Entity<User>().HasOne(u => u.Business).WithOne(x => x.Owner).HasForeignKey<Business>(x => x.OwnerId);
        b.Entity<Business>().HasMany(x => x.Locations).WithOne().HasForeignKey(l => l.BusinessId);
        b.Entity<Business>().HasMany(x => x.Campaigns).WithOne(c => c.Business).HasForeignKey(c => c.BusinessId);
        b.Entity<Business>().HasOne(x => x.Notifications).WithOne().HasForeignKey<NotificationSettings>(n => n.BusinessId);
        b.Entity<Business>().HasOne(x => x.Subscription).WithOne().HasForeignKey<Subscription>(s => s.BusinessId);
        b.Entity<Subscription>().HasMany(s => s.Invoices).WithOne().HasForeignKey(i => i.SubscriptionId);
        b.Entity<Campaign>().HasMany(c => c.Bookings).WithOne(x => x.Campaign).HasForeignKey(x => x.CampaignId);
        b.Entity<Booking>().HasMany(x => x.Content).WithOne(c => c.Booking).HasForeignKey(c => c.BookingId);
        b.Entity<Creator>().HasIndex(c => c.Handle).IsUnique();
        b.Entity<Creator>().HasIndex(c => c.UserId).IsUnique();
        b.Entity<BlogPost>().HasIndex(p => p.Slug).IsUnique();
        b.Entity<Campaign>().Property(c => c.ConfigJson).HasColumnType("jsonb");
        b.Entity<Creator>().Property(c => c.AgeJson).HasColumnType("jsonb");
        b.Entity<Creator>().Property(c => c.LocationJson).HasColumnType("jsonb");
        b.Entity<NotificationSettings>().Property(c => c.PreferencesJson).HasColumnType("jsonb");
        b.Entity<Booking>().Property(c => c.CreatorFeedbackTagsJson).HasColumnType("jsonb");
        b.Entity<Booking>().Property(c => c.SuggestedSlotsJson).HasColumnType("jsonb");
        b.Entity<Booking>().Property(c => c.ProposedSlotsJson).HasColumnType("jsonb");
        b.Entity<Booking>().HasMany(x => x.Events).WithOne().HasForeignKey(e => e.BookingId);
        b.Entity<BlockedCreator>().HasIndex(x => new { x.BusinessId, x.CreatorId }).IsUnique();
        b.Entity<BlockedVenue>().HasIndex(x => new { x.CreatorId, x.BusinessId }).IsUnique();
        b.Entity<Location>().Property(c => c.OpeningHoursJson).HasColumnType("jsonb");

        foreach (var e in new[] { typeof(Campaign), typeof(Booking), typeof(ContentItem), typeof(User), typeof(Subscription) })
        {
            foreach (var p in b.Entity(e).Metadata.GetProperties().Where(p => p.ClrType.IsEnum || Nullable.GetUnderlyingType(p.ClrType)?.IsEnum == true))
                p.SetProviderClrType(typeof(string));
        }
        foreach (var p in b.Model.GetEntityTypes().SelectMany(t => t.GetProperties()).Where(p => p.ClrType == typeof(decimal) || p.ClrType == typeof(decimal?)))
            p.SetColumnType("numeric(12,2)");
    }
}
