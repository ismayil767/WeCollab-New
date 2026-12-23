import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/enums.dart';
import '../models/notification.dart';
import '../models/venue.dart';
import '../models/venue_profile.dart';
import 'media.dart';

/// JSON from `/api/creator/*` into the app's models.
///
/// Kept apart from the models so they stay plain data and the mock backend
/// does not depend on any wire format.

typedef Json = Map<String, dynamic>;

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

List<DateTime> _dates(Object? v) => v is List
    ? v.map(_date).whereType<DateTime>().toList()
    : const <DateTime>[];

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

List<Json> _list(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const <Json>[];

Venue venueFromJson(Json j) => Venue(
      id: '${j['id']}',
      name: j['name'] as String? ?? '',
      category: j['category'] as String? ?? '',
      district: j['district'] as String? ?? j['city'] as String? ?? 'Baku',
      address: j['address'] as String? ?? '',
      logo: resolveMedia(j['logoUrl'] as String?),
      about: j['about'] as String?,
      rating: (j['rating'] as num?)?.toDouble() ?? 0,
      collabs: _int(j['collabs']),
      opensAt: j['opensAt'] as String? ?? '09:00',
      closesAt: j['closesAt'] as String? ?? '23:00',
      openToday: j['openToday'] as bool? ?? true,
    );

Campaign campaignFromJson(Json j) {
  final id = '${j['id']}';
  return Campaign(
    id: id,
    name: j['name'] as String? ?? '',
    venue: venueFromJson(j['venue'] as Json),
    type: campaignTypeFrom(j['type'] as String?),
    status: campaignStatusFrom(j['status'] as String?),
    offerSummary: j['offerSummary'] as String? ?? '',
    details: j['details'] as String? ?? '',
    cover: resolveMedia(j['coverUrl'] as String?) ?? fallbackCover(id),
    deliverables: _list(j['deliverables'])
        .map((d) => Deliverable(
              count: _int(d['count'], 1),
              type: contentTypeFrom(d['type'] as String?),
              platform: platformFrom(d['platform'] as String?),
              note: d['note'] as String?,
            ))
        .toList(),
    tiers: _list(j['tiers'])
        .map((t) => OfferTier(
              platform: platformFrom(t['platform'] as String?),
              minFollowers: _int(t['minFollowers']),
              reward: t['reward'] as String? ?? '',
            ))
        .toList(),
    categories:
        (j['categories'] as List? ?? const []).map((e) => '$e').toList(),
    creatorsNeeded: _int(j['creatorsNeeded'], 1),
    spotsTaken: _int(j['spotsTaken']),
    minFollowers: _int(j['minFollowers']),
    guestsAllowed: _int(j['guestsAllowed'], 1),
    startDate: _date(j['startDate']),
    endDate: _date(j['endDate']),
    applicationDeadline: _date(j['applicationDeadline']),
    autoApprove: j['autoApprove'] as bool? ?? false,
    requirements:
        (j['requirements'] as List? ?? const []).map((e) => '$e').toList(),
    matchScore: _int(j['matchScore']),
    postedAt: _date(j['postedAt']),
    perk: j['perk'] as String?,
    tagHandle: j['tagHandle'] as String?,
    daysLabel: j['daysLabel'] as String? ?? 'Any day',
    bookAheadLabel: j['bookAheadLabel'] as String? ?? 'At least 2 days',
    minAge: _int(j['minAge'], 18),
    saved: j['saved'] as bool? ?? false,
  );
}

ContentItem contentFromJson(Json j) => ContentItem(
      id: '${j['id']}',
      bookingId: '${j['bookingId']}',
      type: contentTypeFrom(j['type'] as String?),
      platform: platformFrom(j['platform'] as String?),
      thumbnail: resolveMedia(j['thumbnailUrl'] as String?) ?? '',
      url: j['url'] as String?,
      views: _int(j['views']),
      reach: _int(j['reach']),
      likes: _int(j['likes']),
      comments: _int(j['comments']),
      saves: _int(j['saves']),
      shares: _int(j['shares']),
      approved: j['approved'] as bool? ?? true,
      postedAt: _date(j['postedAt']),
      campaignName: j['campaignName'] as String? ?? '',
      venueName: j['venueName'] as String? ?? '',
    );

Booking bookingFromJson(Json j) => Booking(
      id: '${j['id']}',
      campaign: campaignFromJson(j['campaign'] as Json),
      status: bookingStatusFrom(j['status'] as String?),
      appliedAt: _date(j['appliedAt']) ?? DateTime.now(),
      message: j['message'] as String?,
      suggestedSlots: _dates(j['suggestedSlots']),
      proposedSlots: _dates(j['proposedSlots']),
      proposalNote: j['proposalNote'] as String?,
      visitAt: _date(j['visitAt']),
      guests: _int(j['guests'], 1),
      expiresAt: _date(j['expiresAt']),
      contentDueAt: _date(j['contentDueAt']),
      declineReason: j['declineReason'] as String?,
      cancelReason: j['cancelReason'] as String?,
      needsConfirmation: j['needsConfirmation'] as bool? ?? false,
      invited: j['invited'] as bool? ?? false,
      inviteNote: j['inviteNote'] as String?,
      rating: j['rating'] is num ? (j['rating'] as num).toInt() : null,
      feedback: j['feedback'] as String?,
      content: _list(j['content']).map(contentFromJson).toList(),
      events: _list(j['events'])
          .map((e) => BookingEvent(
                kind: e['kind'] as String? ?? '',
                title: e['title'] as String? ?? '',
                subtitle: e['subtitle'] as String?,
                at: _date(e['at']) ?? DateTime.now(),
              ))
          .toList(),
    );

AppNotification notificationFromJson(Json j, {required bool read}) {
  final kindName = j['kind'] as String? ?? 'system';
  return AppNotification(
    id: '${j['id']}',
    kind: InboxKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => InboxKind.system,
    ),
    venueName: j['venueName'] as String? ?? '',
    title: j['title'] as String? ?? '',
    at: _date(j['at']) ?? DateTime.now(),
    body: j['body'] as String?,
    actionLabel: j['actionLabel'] as String?,
    bookingId: j['bookingId'] == null ? null : '${j['bookingId']}',
    campaignId: j['campaignId'] == null ? null : '${j['campaignId']}',
    read: read,
  );
}

VenueProfile venueProfileFromJson(Json j) {
  final locations = _list(j['locations']);
  final first = locations.isEmpty ? null : locations.first;
  return VenueProfile(
    venue: Venue(
      id: '${j['id']}',
      name: j['name'] as String? ?? '',
      category: j['category'] as String? ?? '',
      district: first?['city'] as String? ?? 'Baku',
      address: first?['address'] as String? ?? '',
      logo: resolveMedia(j['logoUrl'] as String?),
      about: j['about'] as String?,
      rating: (j['rating'] as num?)?.toDouble() ?? 0,
      collabs: _int(j['collabs']),
    ),
    website: j['website'] as String?,
    instagram: j['instagram'] as String?,
    cover: resolveMedia(j['coverUrl'] as String?),
    locations: locations
        .map((l) => VenueLocation(
              id: '${l['id']}',
              name: l['name'] as String? ?? '',
              address: l['address'] as String? ?? '',
              city: l['city'] as String? ?? 'Baku',
            ))
        .toList(),
    campaigns: _list(j['campaigns']).map(campaignFromJson).toList(),
    reviews: _list(j['reviews'])
        .map((r) => VenueReview(
              creator: r['creator'] as String? ?? '',
              rating: _int(r['rating']),
              quote: r['quote'] as String? ?? '',
              campaign: r['campaign'] as String? ?? '',
              at: _date(r['at']),
            ))
        .toList(),
    blocked: j['blocked'] as bool? ?? false,
  );
}
