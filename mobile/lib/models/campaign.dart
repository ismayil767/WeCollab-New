import 'enums.dart';
import 'venue.dart';

/// One deliverable the venue asks for, e.g. "1 Reel on Instagram".
class Deliverable {
  const Deliverable({
    required this.count,
    required this.type,
    required this.platform,
    this.note,
  });

  final int count;
  final ContentType type;
  final Platform platform;
  final String? note;

  /// "Reel" for one, "Reels" / "Stories" for several.
  String get typeLabel =>
      count == 1 ? type.label : (type == ContentType.story ? 'Stories' : '${type.label}s');

  String get label => '$count $typeLabel on ${platform.label}';
  String get shortLabel => '$count $typeLabel';
}

/// A follower tier the venue pays or rewards against.
class OfferTier {
  const OfferTier({
    required this.platform,
    required this.minFollowers,
    required this.reward,
    this.fee,
  });

  final Platform platform;
  final int minFollowers;
  final String reward;
  final int? fee;
}

class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.venue,
    required this.type,
    required this.status,
    required this.offerSummary,
    required this.details,
    required this.cover,
    required this.deliverables,
    this.gallery = const [],
    this.tiers = const [],
    this.categories = const [],
    this.creatorsNeeded = 2,
    this.spotsTaken = 0,
    this.minFollowers = 0,
    this.fee,
    this.guestsAllowed = 2,
    this.startDate,
    this.endDate,
    this.applicationDeadline,
    this.contentDueDays = 5,
    this.autoApprove = false,
    this.requirements = const [],
    this.matchScore = 0,
    this.postedAt,
    this.perk,
    this.perkWorth,
    this.guestNote,
    this.tagHandle,
    this.daysLabel = 'Any day',
    this.bookAheadLabel = 'At least 2 days',
    this.venueNote,
    this.minAge = 18,
    this.saved = false,
  });

  final String id;
  final String name;
  final Venue venue;
  final CampaignType type;
  final CampaignStatus status;
  final String offerSummary;
  final String details;
  final String cover;
  final List<String> gallery;
  final List<Deliverable> deliverables;
  final List<OfferTier> tiers;
  final List<String> categories;
  final int creatorsNeeded;
  final int spotsTaken;
  final int minFollowers;
  final int? fee;
  final int guestsAllowed;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? applicationDeadline;
  final int contentDueDays;
  final bool autoApprove;
  final List<String> requirements;

  /// 0–100. How well the campaign fits the signed-in creator.
  final int matchScore;
  final DateTime? postedAt;

  /// "Brunch for two, drinks included" — the headline of "You get".
  final String? perk;

  /// "Worth up to 80 AZN".
  final String? perkWorth;

  /// "Bring a friend to film with".
  final String? guestNote;

  /// The handle the creator must tag, e.g. @cupcup.baku.
  final String? tagHandle;

  /// "Any day", "Weekdays only".
  final String daysLabel;

  /// "At least 2 days".
  final String bookAheadLabel;

  /// The venue's own note on Campaign detail.
  final String? venueNote;
  final int minAge;
  final bool saved;

  int get spotsLeft => (creatorsNeeded - spotsTaken).clamp(0, creatorsNeeded);
  bool get isFull => spotsLeft == 0;
  bool get isOngoing => endDate == null;

  String get deliverablesLabel =>
      deliverables.map((d) => d.shortLabel).join(' · ');

  /// "In exchange for 1 Reel and 2 Stories"
  String get exchangeLabel {
    if (deliverables.isEmpty) return offerSummary;
    final parts = deliverables.map((d) => d.shortLabel).toList();
    final joined = parts.length == 1
        ? parts.first
        : '${parts.sublist(0, parts.length - 1).join(', ')} and ${parts.last}';
    return 'In exchange for $joined';
  }
}

extension CampaignView on Campaign {
  /// "2 of 3 spots left", as on Campaign detail.
  String get spotsLabel => spotsLeft == 0
      ? 'Full'
      : '$spotsLeft of $creatorsNeeded spot${creatorsNeeded > 1 ? 's' : ''} left';

  /// "2 spots left", the dark pill on a feed card.
  String get spotsShort =>
      '$spotsLeft spot${spotsLeft == 1 ? '' : 's'} left';

  /// "1 Reel · 3 Stories · 150 AZN fee" — the hero subline.
  String get heroLine {
    final parts = deliverables.map((d) => d.shortLabel).toList();
    if (fee != null && fee! > 0) parts.add('$fee AZN fee');
    return parts.join(' · ');
  }

  Campaign toggleSaved() => copyWithSaved(!saved);

  Campaign copyWithSaved(bool value) => Campaign(
        id: id,
        name: name,
        venue: venue,
        type: type,
        status: status,
        offerSummary: offerSummary,
        details: details,
        cover: cover,
        deliverables: deliverables,
        gallery: gallery,
        tiers: tiers,
        categories: categories,
        creatorsNeeded: creatorsNeeded,
        spotsTaken: spotsTaken,
        minFollowers: minFollowers,
        fee: fee,
        guestsAllowed: guestsAllowed,
        startDate: startDate,
        endDate: endDate,
        applicationDeadline: applicationDeadline,
        contentDueDays: contentDueDays,
        autoApprove: autoApprove,
        requirements: requirements,
        matchScore: matchScore,
        postedAt: postedAt,
        perk: perk,
        perkWorth: perkWorth,
        guestNote: guestNote,
        tagHandle: tagHandle,
        daysLabel: daysLabel,
        bookAheadLabel: bookAheadLabel,
        venueNote: venueNote,
        minAge: minAge,
        saved: value,
      );
}
