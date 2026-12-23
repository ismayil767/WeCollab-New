/// Mirrors `api/Domain/Entities.cs` so the mock layer and a future creator API
/// speak the same language.

enum CampaignStatus { draft, scheduled, active, completed }

enum CampaignType {
  barter('Barter'),
  paid('Paid'),
  hybrid('Barter + fee');

  const CampaignType(this.label);
  final String label;
}

enum BookingStatus {
  applied('Applied'),
  declined('Declined'),
  upcoming('Upcoming'),
  inProgress('In progress'),
  completed('Completed'),
  archived('Archived'),
  cancelled('Cancelled'),
  expired('Expired'),
  noShow('No show');

  const BookingStatus(this.label);
  final String label;

  bool get isOpen => this == applied;
  bool get isActive => this == upcoming || this == inProgress;
  bool get isClosed =>
      this == declined ||
      this == archived ||
      this == cancelled ||
      this == expired ||
      this == noShow;
}

enum ContentType {
  reel('Reel'),
  story('Story'),
  post('Post'),
  video('Video');

  const ContentType(this.label);
  final String label;
}

enum Platform {
  instagram('Instagram'),
  tiktok('TikTok');

  const Platform(this.label);
  final String label;
}

T _parse<T extends Enum>(List<T> values, String? raw, T fallback) {
  if (raw == null) return fallback;
  final key = raw.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  for (final v in values) {
    if (v.name.toLowerCase() == key) return v;
  }
  return fallback;
}

CampaignStatus campaignStatusFrom(String? raw) =>
    _parse(CampaignStatus.values, raw, CampaignStatus.active);
CampaignType campaignTypeFrom(String? raw) =>
    _parse(CampaignType.values, raw, CampaignType.barter);
BookingStatus bookingStatusFrom(String? raw) =>
    _parse(BookingStatus.values, raw, BookingStatus.applied);
ContentType contentTypeFrom(String? raw) =>
    _parse(ContentType.values, raw, ContentType.reel);
Platform platformFrom(String? raw) =>
    _parse(Platform.values, raw, Platform.instagram);
