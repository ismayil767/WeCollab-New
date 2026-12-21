import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/notification.dart';
import 'api_client.dart';
import 'api_mappers.dart';
import 'creator_repository.dart';

/// HTTP implementation against the WeCollab API's creator surface
/// (`api/Controllers/CreatorAppController.cs`).
///
/// It reads and writes the same bookings the venue sees in the web dashboard,
/// so an application sent from here appears there, and a venue's reply shows up
/// here.
class ApiCreatorRepository implements CreatorRepository {
  ApiCreatorRepository(this._api);

  final ApiClient _api;

  /// Inbox items are derived on the server from booking history, so which ones
  /// have been opened is remembered here, per run.
  final Set<String> _readNotifications = {};

  Creator _session(dynamic res) {
    final map = res as Json;
    _api.token = map['token'] as String?;
    return Creator.fromJson(map['creator'] as Json);
  }

  @override
  Future<Creator> signIn({
    required String email,
    required String password,
  }) async =>
      _session(await _api.post('/api/creator/auth/login', {
        'email': email.trim(),
        'password': password,
      }));

  @override
  Future<Creator> signUp({
    required String name,
    required String email,
    required String password,
  }) async =>
      _session(await _api.post('/api/creator/auth/register', {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      }));

  @override
  Future<void> signOut() async {
    _api.token = null;
    _readNotifications.clear();
  }

  @override
  Future<Creator?> restoreSession() async {
    if (_api.token == null) return null;
    return Creator.fromJson(await _api.get('/api/creator/me') as Json);
  }

  @override
  Future<Creator> updateProfile(Creator c) async => Creator.fromJson(
        await _api.put('/api/creator/me', {
          'name': c.name,
          'handle': c.handle,
          'bio': c.bio,
          'city': c.city,
          'instagram': c.instagram,
          'tikTok': c.tiktok,
          'categories': c.categories,
          'phone': c.phone,
        }) as Json,
      );

  @override
  Future<List<Campaign>> campaigns({
    String? query,
    Set<String> categories = const {},
    Set<String> types = const {},
    String? district,
    bool matchesOnly = false,
  }) async {
    final res = await _api.get('/api/creator/campaigns', {
      'q': query,
      'categories': categories.join(','),
      'types': types.join(','),
      'district': district,
      if (matchesOnly) 'matchesOnly': 'true',
    }) as List;
    return res.whereType<Json>().map(campaignFromJson).toList();
  }

  @override
  Future<Campaign> campaign(String id) async =>
      campaignFromJson(await _api.get('/api/creator/campaigns/$id') as Json);

  @override
  Future<List<Booking>> bookings() async {
    final res = await _api.get('/api/creator/bookings') as List;
    return res.whereType<Json>().map(bookingFromJson).toList();
  }

  @override
  Future<Booking> apply({
    required String campaignId,
    required List<DateTime> slots,
    required int guests,
    String? message,
  }) async =>
      bookingFromJson(await _api.post('/api/creator/bookings', {
        'campaignId': campaignId,
        'slots': slots.map((s) => s.toUtc().toIso8601String()).toList(),
        'guests': guests,
        'message': message,
      }) as Json);

  @override
  Future<Booking> acceptProposedSlot(String bookingId, DateTime slot) async =>
      bookingFromJson(
        await _api.post('/api/creator/bookings/$bookingId/accept-slot', {
          'slot': slot.toUtc().toIso8601String(),
        }) as Json,
      );

  @override
  Future<Booking> withdraw(String bookingId, String reason) async =>
      bookingFromJson(
        await _api.post('/api/creator/bookings/$bookingId/withdraw', {
          'reason': reason,
        }) as Json,
      );

  @override
  Future<Booking> submitContent({
    required String bookingId,
    required ContentItem item,
  }) async =>
      bookingFromJson(
        await _api.post('/api/creator/bookings/$bookingId/content', {
          'type': item.type.name,
          'platform': item.platform.name,
          'url': item.url,
          // Only a real link can be shown to the venue; a bundled asset can't.
          'thumbnailUrl':
              item.thumbnail.startsWith('http') ? item.thumbnail : null,
        }) as Json,
      );

  @override
  Future<Booking> rateVenue(
    String bookingId,
    int rating,
    String? feedback,
  ) async =>
      bookingFromJson(
        await _api.post('/api/creator/bookings/$bookingId/rating', {
          'rating': rating,
          'feedback': feedback,
        }) as Json,
      );

  @override
  Future<List<ContentItem>> content() async {
    final res = await _api.get('/api/creator/content') as List;
    return res.whereType<Json>().map(contentFromJson).toList();
  }

  @override
  Future<List<AppNotification>> notifications() async {
    final res = await _api.get('/api/creator/notifications') as List;
    return res
        .whereType<Json>()
        .map((j) => notificationFromJson(
              j,
              read: _readNotifications.contains('${j['id']}'),
            ))
        .toList();
  }

  @override
  Future<void> markNotificationRead(String id) async =>
      _readNotifications.add(id);

  @override
  Future<List<String>> districts() async => const [
        'Nasimi', 'Sabail', 'Yasamal', 'Narimanov', 'Khatai', 'Nizami',
      ];

  @override
  Future<List<String>> categories() async => const [
        'Food', 'Café', 'Lifestyle', 'Beauty', 'Travel', 'Fitness', 'Nightlife',
      ];
}
