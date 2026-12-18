import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/notification.dart';
import 'api_client.dart';
import 'creator_repository.dart';

/// HTTP implementation against the creator-facing API.
///
/// The WeCollab API is business-facing today — there is no `/api/creator/*`
/// surface yet. The routes below are the shape the app expects; each one that
/// has no server counterpart throws until it is built, so switching
/// [kUseMockBackend] to false fails loudly instead of silently.
class ApiCreatorRepository implements CreatorRepository {
  ApiCreatorRepository(this._api);

  final ApiClient _api;

  Never _todo(String route) => throw UnimplementedError(
        'The API does not serve $route yet. See mobile/README.md.',
      );

  @override
  Future<Creator> signIn({
    required String email,
    required String password,
  }) async {
    final res = await _api.post('/api/auth/creator/login', {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    _api.token = res['token'] as String?;
    return Creator.fromJson(res['creator'] as Map<String, dynamic>);
  }

  @override
  Future<Creator> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _api.post('/api/auth/creator/signup', {
      'name': name,
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    _api.token = res['token'] as String?;
    return Creator.fromJson(res['creator'] as Map<String, dynamic>);
  }

  @override
  Future<void> signOut() async => _api.token = null;

  @override
  Future<Creator?> restoreSession() async {
    if (_api.token == null) return null;
    final res = await _api.get('/api/creator/me') as Map<String, dynamic>;
    return Creator.fromJson(res);
  }

  @override
  Future<Creator> updateProfile(Creator creator) => _todo('PUT /api/creator/me');

  @override
  Future<List<Campaign>> campaigns({
    String? query,
    Set<String> categories = const {},
    Set<String> types = const {},
    String? district,
    bool matchesOnly = false,
  }) =>
      _todo('GET /api/creator/campaigns');

  @override
  Future<Campaign> campaign(String id) =>
      _todo('GET /api/creator/campaigns/$id');

  @override
  Future<List<Booking>> bookings() => _todo('GET /api/creator/bookings');

  @override
  Future<Booking> apply({
    required String campaignId,
    required List<DateTime> slots,
    required int guests,
    String? message,
  }) =>
      _todo('POST /api/creator/campaigns/$campaignId/apply');

  @override
  Future<Booking> acceptProposedSlot(String bookingId, DateTime slot) =>
      _todo('POST /api/creator/bookings/$bookingId/accept-slot');

  @override
  Future<Booking> withdraw(String bookingId, String reason) =>
      _todo('POST /api/creator/bookings/$bookingId/withdraw');

  @override
  Future<Booking> submitContent({
    required String bookingId,
    required ContentItem item,
  }) =>
      _todo('POST /api/creator/bookings/$bookingId/content');

  @override
  Future<Booking> rateVenue(String bookingId, int rating, String? feedback) =>
      _todo('POST /api/creator/bookings/$bookingId/rating');

  @override
  Future<List<ContentItem>> content() => _todo('GET /api/creator/content');

  @override
  Future<List<AppNotification>> notifications() =>
      _todo('GET /api/creator/notifications');

  @override
  Future<void> markNotificationRead(String id) =>
      _todo('POST /api/creator/notifications/$id/read');

  @override
  Future<List<String>> districts() async => const [
        'Nasimi', 'Sabail', 'Yasamal', 'Narimanov', 'Khatai', 'Nizami',
      ];

  @override
  Future<List<String>> categories() async => const [
        'Food', 'Café', 'Lifestyle', 'Beauty', 'Travel', 'Fitness', 'Nightlife',
      ];
}
