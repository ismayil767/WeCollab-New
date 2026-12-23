import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/notification.dart';
import '../models/venue_profile.dart';
import '../models/venue.dart';

/// What came back from Instagram: a session, or a new account that still
/// needs an email address.
sealed class InstagramResult {
  const InstagramResult();
}

class InstagramSignedIn extends InstagramResult {
  const InstagramSignedIn(this.creator);
  final Creator creator;
}

class InstagramNeedsEmail extends InstagramResult {
  const InstagramNeedsEmail({required this.pending, this.username});

  /// Opaque and short-lived; handed back to the API with the email address.
  final String pending;
  final String? username;
}

/// Everything the creator app needs from a backend.
///
/// Two implementations live beside this file: [MockCreatorRepository], which
/// runs entirely on device, and [ApiCreatorRepository], which talks to the
/// WeCollab API once creator-facing endpoints exist.
abstract interface class CreatorRepository {
  Future<Creator> signIn({required String email, required String password});
  Future<Creator> signUp({
    required String name,
    required String email,
    required String password,
  });

  /// Opens Instagram's login in the browser. Returns null when the person
  /// closes it without signing in.
  Future<InstagramResult?> signInWithInstagram();

  /// Creates the account once the person has given the email address that
  /// Instagram doesn't share.
  Future<Creator> completeInstagram({
    required String pending,
    required String email,
  });
  Future<void> signOut();
  Future<Creator?> restoreSession();
  Future<Creator> updateProfile(Creator creator);

  Future<List<Campaign>> campaigns({
    String? query,
    Set<String> categories = const {},
    Set<String> types = const {},
    String? district,
    bool matchesOnly = false,
  });
  Future<Campaign> campaign(String id);

  Future<List<Booking>> bookings();
  Future<Booking> apply({
    required String campaignId,
    required List<DateTime> slots,
    required int guests,
    String? message,
  });
  Future<Booking> acceptProposedSlot(String bookingId, DateTime slot);
  Future<Booking> withdraw(String bookingId, String reason);
  Future<Booking> submitContent({
    required String bookingId,
    required ContentItem item,
  });
  Future<Booking> rateVenue(String bookingId, int rating, String? feedback);

  Future<List<ContentItem>> content();
  Future<List<AppNotification>> notifications();
  Future<void> markNotificationRead(String id);

  // ---- Sign-up, review and account -------------------------------------
  /// Checks the 6-digit code. Throws with a readable message when it's wrong.
  Future<void> verifyEmail(String code);

  /// Sends a fresh code. In development the API hands the code back so the
  /// flow can be tried without a mail provider; otherwise null.
  Future<String?> resendCode();
  Future<Creator> submitForReview();
  Future<String?> requestPasswordReset(String email);
  Future<void> verifyResetCode(String email, String code);
  Future<void> resetPassword(String email, String code, String password);
  Future<void> changePassword(String? current, String next);
  Future<void> deleteAccount();
  Future<void> contactSupport(String topic, String message);

  // ---- Venues -----------------------------------------------------------
  Future<VenueProfile> venueProfile(String id);
  Future<List<Venue>> blockedVenues();
  Future<void> blockVenue(String id);
  Future<void> unblockVenue(String id);
  Future<void> reportVenue(String id, String reason, String? details);
  Future<void> reportBooking(String bookingId, String reason, String? details);

  Future<List<String>> districts();
  Future<List<String>> categories();
}
