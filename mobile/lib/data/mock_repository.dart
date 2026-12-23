import 'dart:async';

import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/enums.dart';
import '../models/notification.dart';
import '../models/venue.dart';
import '../models/venue_profile.dart';
import 'creator_repository.dart';
import 'mock_data.dart';

/// An in-memory backend so the app runs with nothing else on the machine.
/// Every call takes a short, deliberate delay so loading states are real.
class MockCreatorRepository implements CreatorRepository {
  MockCreatorRepository({this.latency = const Duration(milliseconds: 350)});

  final Duration latency;

  Creator _creator = mockCreator;
  Creator? _session;
  late List<Booking> _bookings = List.of(mockBookings);
  late List<AppNotification> _notifications = List.of(mockNotifications);

  Future<T> _wait<T>(T value) =>
      Future<T>.delayed(latency, () => value);

  @override
  Future<Creator> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (password.length < 6) {
      throw const AuthException('That password is too short.');
    }
    _session = _creator.copyWith(email: email);
    _creator = _session!;
    return _session!;
  }

  @override
  Future<Creator> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (password.length < 8) {
      throw const AuthException('Use at least 8 characters.');
    }
    final handle = name.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '.');
    _session = Creator(
      id: 'c-new',
      name: name,
      handle: handle,
      email: email,
      city: 'Baku',
      avatar: 'assets/img/creators/7.jpg',
      bio: '',
      followers: 0,
      categories: const [],
    );
    _creator = _session!;
    _bookings = [];
    return _session!;
  }

  /// Sample data has no Instagram behind it, so this acts like a new account.
  @override
  Future<InstagramResult?> signInWithInstagram() => _wait(
        const InstagramNeedsEmail(pending: 'mock', username: 'new.creator'),
      );

  @override
  Future<Creator> completeInstagram({
    required String pending,
    required String email,
  }) async {
    await signUp(name: 'New Creator', email: email, password: 'instagram');
    return _creator = _session = _session!.copyWith(instagram: 'new.creator');
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(latency);
    _session = null;
    _creator = mockCreator;
    _bookings = List.of(mockBookings);
    _notifications = List.of(mockNotifications);
  }

  @override
  Future<Creator?> restoreSession() => _wait(_session);

  @override
  Future<Creator> updateProfile(Creator creator) async {
    await Future<void>.delayed(latency);
    _creator = creator;
    _session = creator;
    return creator;
  }

  @override
  Future<List<Campaign>> campaigns({
    String? query,
    Set<String> categories = const {},
    Set<String> types = const {},
    String? district,
    bool matchesOnly = false,
  }) async {
    // The feed shows every open campaign, as the design does; a campaign you
    // have already applied to is marked on its detail screen instead.
    var list = mockCampaigns.toList();

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      list = list
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              c.venue.name.toLowerCase().contains(q) ||
              c.offerSummary.toLowerCase().contains(q))
          .toList();
    }
    if (categories.isNotEmpty) {
      list = list
          .where((c) => c.categories.any(categories.contains))
          .toList();
    }
    if (types.isNotEmpty) {
      list = list.where((c) => types.contains(c.type.name)).toList();
    }
    if (district != null) {
      list = list.where((c) => c.venue.district == district).toList();
    }
    if (matchesOnly) {
      list = list.where((c) => c.matchScore >= 80).toList();
    }
    list.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return _wait(list);
  }

  @override
  Future<Campaign> campaign(String id) =>
      _wait(mockCampaigns.firstWhere((c) => c.id == id));

  @override
  Future<List<Booking>> bookings() => _wait(List.of(_bookings));

  @override
  Future<Booking> apply({
    required String campaignId,
    required List<DateTime> slots,
    required int guests,
    String? message,
  }) async {
    await Future<void>.delayed(latency);
    final campaign = mockCampaigns.firstWhere((c) => c.id == campaignId);
    final booking = Booking(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
      campaign: campaign,
      status: BookingStatus.applied,
      appliedAt: DateTime.now(),
      message: message,
      suggestedSlots: slots,
      guests: guests,
      expiresAt: DateTime.now().add(const Duration(days: 6)),
      events: [
        BookingEvent(
          kind: 'applied',
          title: 'You applied',
          at: DateTime.now(),
        ),
      ],
    );
    _bookings = [booking, ..._bookings];
    return booking;
  }

  @override
  Future<Booking> acceptProposedSlot(String bookingId, DateTime slot) async {
    await Future<void>.delayed(latency);
    return _replace(bookingId, (b) {
      final due = slot.add(Duration(days: b.campaign.contentDueDays));
      return b.copyWith(
        status: BookingStatus.upcoming,
        visitAt: slot,
        proposedSlots: const [],
        contentDueAt: due,
        events: [
          ...b.events,
          BookingEvent(
            kind: 'accepted',
            title: 'You accepted a new time',
            at: DateTime.now(),
          ),
        ],
      );
    });
  }

  @override
  Future<Booking> withdraw(String bookingId, String reason) async {
    await Future<void>.delayed(latency);
    return _replace(
      bookingId,
      (b) => b.copyWith(
        status: BookingStatus.cancelled,
        cancelReason: reason,
        events: [
          ...b.events,
          BookingEvent(
            kind: 'cancelled',
            title: 'You withdrew',
            subtitle: reason,
            at: DateTime.now(),
          ),
        ],
      ),
    );
  }

  @override
  Future<Booking> submitContent({
    required String bookingId,
    required ContentItem item,
  }) async {
    await Future<void>.delayed(latency);
    return _replace(bookingId, (b) {
      final content = [...b.content, item];
      final required = b.deliverablesRequired;
      final done = content.length >= required;
      return b.copyWith(
        content: content,
        status: done ? BookingStatus.completed : b.status,
        events: [
          ...b.events,
          BookingEvent(
            kind: 'content',
            title: 'You submitted 1 ${item.type.label}',
            at: DateTime.now(),
          ),
          if (done)
            BookingEvent(
              kind: 'completed',
              title: 'All deliverables submitted',
              at: DateTime.now(),
            ),
        ],
      );
    });
  }

  @override
  Future<Booking> rateVenue(
    String bookingId,
    int rating,
    String? feedback,
  ) async {
    await Future<void>.delayed(latency);
    return _replace(
      bookingId,
      (b) => b.copyWith(rating: rating, feedback: feedback),
    );
  }

  @override
  Future<List<ContentItem>> content() async {
    final items = _bookings.expand((b) => b.content).toList()
      ..sort((a, b) =>
          (b.postedAt ?? DateTime(0)).compareTo(a.postedAt ?? DateTime(0)));
    return _wait(items);
  }

  @override
  Future<List<AppNotification>> notifications() =>
      _wait(List.of(_notifications));

  @override
  Future<void> markNotificationRead(String id) async {
    _notifications = [
      for (final n in _notifications) n.id == id ? n.markRead() : n,
    ];
  }

  // ---- Sign-up, review and account --------------------------------------
  @override
  Future<void> verifyEmail(String code) async {
    await Future<void>.delayed(latency);
    if (code.length != 6) throw const AuthException('Enter all 6 digits.');
  }

  @override
  Future<String?> resendCode() => _wait('123456');

  @override
  Future<Creator> submitForReview() => _wait(_creator);

  @override
  Future<String?> requestPasswordReset(String email) => _wait('123456');

  @override
  Future<void> verifyResetCode(String email, String code) async {
    await Future<void>.delayed(latency);
    if (code.length != 6) throw const AuthException('Enter all 6 digits.');
  }

  @override
  Future<void> resetPassword(String email, String code, String password) =>
      _wait(null);

  @override
  Future<void> changePassword(String? current, String next) async {
    await Future<void>.delayed(latency);
    if (next.length < 8) {
      throw const AuthException('Use at least 8 characters.');
    }
  }

  @override
  Future<void> deleteAccount() async {
    await Future<void>.delayed(latency);
    _session = null;
  }

  @override
  Future<void> contactSupport(String topic, String message) => _wait(null);

  // ---- Venues -----------------------------------------------------------
  final Set<String> _blocked = {};

  Venue _venue(String id) => mockCampaigns
      .map((c) => c.venue)
      .firstWhere((v) => v.id == id, orElse: () => venueCupCup);

  @override
  Future<VenueProfile> venueProfile(String id) {
    final venue = _venue(id);
    return _wait(VenueProfile(
      venue: venue,
      blocked: _blocked.contains(id),
      locations: [
        VenueLocation(
          id: '${venue.id}-1',
          name: venue.name,
          address: venue.address,
          city: venue.district,
        ),
      ],
      campaigns: mockCampaigns.where((c) => c.venue.id == id).toList(),
    ));
  }

  @override
  Future<List<Venue>> blockedVenues() =>
      _wait(_blocked.map(_venue).toList());

  @override
  Future<void> blockVenue(String id) async => _blocked.add(id);

  @override
  Future<void> unblockVenue(String id) async => _blocked.remove(id);

  @override
  Future<void> reportVenue(String id, String reason, String? details) =>
      _wait(null);

  @override
  Future<void> reportBooking(
    String bookingId,
    String reason,
    String? details,
  ) =>
      _wait(null);

  @override
  Future<List<String>> districts() => _wait(kDistricts.toList());

  @override
  Future<List<String>> categories() => _wait(kCategories.toList());

  Booking _replace(String id, Booking Function(Booking) update) {
    final i = _bookings.indexWhere((b) => b.id == id);
    if (i == -1) throw StateError('No booking $id');
    final next = update(_bookings[i]);
    _bookings = [..._bookings]..[i] = next;
    return next;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}
