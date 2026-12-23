import 'package:flutter/foundation.dart';

import '../data/creator_repository.dart';
import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/enums.dart';
import '../models/notification.dart';

enum Loading { idle, busy, ready, failed }

/// One store for the whole app. Small enough that splitting it would cost more
/// than it saves, and every screen reads from the same snapshot.
class AppState extends ChangeNotifier {
  AppState(this._repo);

  final CreatorRepository _repo;

  /// For one-off calls that don't change shared state (reports, support, venue
  /// pages), so each of those doesn't need its own AppState method.
  CreatorRepository get repo => _repo;

  Creator? _creator;
  Creator? get creator => _creator;
  bool get signedIn => _creator != null;

  // ---- Onboarding and review --------------------------------------------
  bool _onboarding = false;

  /// True from sign-up until the creator finishes the about-you steps.
  bool get inOnboarding => _onboarding;
  void finishOnboarding() {
    _onboarding = false;
    notifyListeners();
  }

  bool _approvedNotice = false;

  /// Set when a pending or refused profile turns out to have been approved.
  bool get approvedNotice => _approvedNotice;
  void dismissApproved() {
    _approvedNotice = false;
    notifyListeners();
  }

  /// Re-reads the profile, e.g. to see whether the review has finished.
  Future<void> reloadCreator() async {
    final before = _creator;
    final next = await _repo.restoreSession();
    if (next == null) return;
    if (before != null && before.reviewStatus != 'Approved' && next.reviewStatus == 'Approved') {
      _approvedNotice = true;
    }
    _creator = next;
    notifyListeners();
  }

  void applyCreator(Creator next) {
    _creator = next;
    notifyListeners();
  }

  Loading _status = Loading.idle;
  Loading get status => _status;
  String? _error;
  String? get error => _error;

  List<Campaign> _campaigns = const [];
  List<Campaign> get campaigns => _campaigns;

  List<Booking> _bookings = const [];
  List<Booking> get bookings => _bookings;

  List<ContentItem> _content = const [];
  List<ContentItem> get content => _content;

  List<AppNotification> _notifications = const [];
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.read).length;

  // ---- Discover filters -------------------------------------------------
  String _query = '';
  String get query => _query;
  Set<String> _categoryFilter = {};
  Set<String> get categoryFilter => _categoryFilter;
  Set<String> _typeFilter = {};
  Set<String> get typeFilter => _typeFilter;
  String? _district;
  String? get district => _district;
  bool _matchesOnly = false;
  bool get matchesOnly => _matchesOnly;

  int get activeFilterCount =>
      _categoryFilter.length +
      _typeFilter.length +
      (_district == null ? 0 : 1) +
      (_matchesOnly ? 1 : 0);

  // ---- Derived booking buckets -----------------------------------------
  List<Booking> get openApplications =>
      _bookings.where((b) => b.status.isOpen).toList();
  List<Booking> get upcoming =>
      _bookings.where((b) => b.status == BookingStatus.upcoming).toList()
        ..sort((a, b) => (a.visitAt ?? DateTime(0))
            .compareTo(b.visitAt ?? DateTime(0)));
  List<Booking> get inProgress =>
      _bookings.where((b) => b.status == BookingStatus.inProgress).toList();
  List<Booking> get completed =>
      _bookings.where((b) => b.status == BookingStatus.completed).toList();
  List<Booking> get archived =>
      _bookings.where((b) => b.status.isClosed).toList();

  /// Things the creator has to answer: invites and proposed times.
  List<Booking> get needsYou =>
      _bookings.where((b) => b.status.isOpen && b.awaitingYou).toList();

  // ---- Saved campaigns --------------------------------------------------
  final Set<String> _saved = <String>{};
  Set<String> get savedIds => _saved;
  bool isSaved(String campaignId) => _saved.contains(campaignId);
  List<Campaign> get savedCampaigns =>
      _campaigns.where((c) => _saved.contains(c.id)).toList();

  void toggleSaved(String campaignId) {
    if (!_saved.remove(campaignId)) _saved.add(campaignId);
    notifyListeners();
  }

  Campaign? campaignById(String id) {
    for (final c in _campaigns) {
      if (c.id == id) return c;
    }
    return null;
  }

  Booking? bookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  // ---- Lifecycle --------------------------------------------------------
  Future<void> bootstrap() async {
    _set(Loading.busy);
    try {
      _creator = await _repo.restoreSession();
      if (_creator != null) await _loadAll();
      _set(Loading.ready);
    } catch (e) {
      _fail(e);
    }
  }

  Future<bool> signIn(String email, String password) async {
    _set(Loading.busy);
    try {
      _creator = await _repo.signIn(email: email, password: password);
      await _loadAll();
      _set(Loading.ready);
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    _set(Loading.busy);
    try {
      _creator = await _repo.signUp(
        name: name,
        email: email,
        password: password,
      );
      _onboarding = true;
      await _loadAll();
      _set(Loading.ready);
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  /// Null when signed in or cancelled; otherwise the details of a new account
  /// that still needs an email address. Throws with a readable message.
  Future<InstagramNeedsEmail?> signInWithInstagram() async {
    switch (await _repo.signInWithInstagram()) {
      case null:
        return null;
      case final InstagramNeedsEmail next:
        return next;
      case InstagramSignedIn(:final creator):
        await _enter(creator);
        return null;
    }
  }

  Future<void> completeInstagram(String pending, String email) async {
    final creator =
        await _repo.completeInstagram(pending: pending, email: email);
    _onboarding = true;
    await _enter(creator);
  }

  Future<void> _enter(Creator creator) async {
    _creator = creator;
    try {
      await _loadAll();
    } catch (_) {
      _creator = null;
      _onboarding = false;
      rethrow;
    }
    _set(Loading.ready);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _creator = null;
    _campaigns = const [];
    _bookings = const [];
    _content = const [];
    _notifications = const [];
    _set(Loading.idle);
  }

  Future<void> saveProfile(Creator next) async {
    _creator = await _repo.updateProfile(next);
    notifyListeners();
  }

  Future<void> refresh() async {
    await _loadAll(notify: true);
    await reloadCreator();
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    _creator = null;
    _campaigns = const [];
    _bookings = const [];
    _content = const [];
    _notifications = const [];
    _set(Loading.idle);
  }

  Future<void> blockVenue(String id) async {
    await _repo.blockVenue(id);
    await reloadCampaigns();
  }

  Future<void> unblockVenue(String id) async {
    await _repo.unblockVenue(id);
    await reloadCampaigns();
  }

  Future<void> _loadAll({bool notify = false}) async {
    final results = await Future.wait([
      _repo.campaigns(
        query: _query,
        categories: _categoryFilter,
        types: _typeFilter,
        district: _district,
        matchesOnly: _matchesOnly,
      ),
      _repo.bookings(),
      _repo.content(),
      _repo.notifications(),
    ]);
    _campaigns = results[0] as List<Campaign>;
    _bookings = results[1] as List<Booking>;
    _content = results[2] as List<ContentItem>;
    _notifications = results[3] as List<AppNotification>;
    if (notify) notifyListeners();
  }

  // ---- Discover ---------------------------------------------------------
  Future<void> search(String q) async {
    _query = q;
    await reloadCampaigns();
  }

  Future<void> setFilters({
    Set<String>? categories,
    Set<String>? types,
    String? district,
    bool clearDistrict = false,
    bool? matchesOnly,
  }) async {
    if (categories != null) _categoryFilter = categories;
    if (types != null) _typeFilter = types;
    if (clearDistrict) {
      _district = null;
    } else if (district != null) {
      _district = district;
    }
    if (matchesOnly != null) _matchesOnly = matchesOnly;
    await reloadCampaigns();
  }

  Future<void> clearFilters() async {
    _categoryFilter = {};
    _typeFilter = {};
    _district = null;
    _matchesOnly = false;
    await reloadCampaigns();
  }

  Future<void> reloadCampaigns() async {
    _campaigns = await _repo.campaigns(
      query: _query,
      categories: _categoryFilter,
      types: _typeFilter,
      district: _district,
      matchesOnly: _matchesOnly,
    );
    notifyListeners();
  }

  // ---- Bookings ---------------------------------------------------------
  Future<Booking> apply({
    required String campaignId,
    required List<DateTime> slots,
    required int guests,
    String? message,
  }) async {
    final booking = await _repo.apply(
      campaignId: campaignId,
      slots: slots,
      guests: guests,
      message: message,
    );
    _bookings = [booking, ..._bookings];
    await reloadCampaigns();
    return booking;
  }

  Future<void> acceptProposedSlot(String bookingId, DateTime slot) async {
    _swap(await _repo.acceptProposedSlot(bookingId, slot));
  }

  Future<void> withdraw(String bookingId, String reason) async {
    _swap(await _repo.withdraw(bookingId, reason));
  }

  Future<void> submitContent(String bookingId, ContentItem item) async {
    _swap(await _repo.submitContent(bookingId: bookingId, item: item));
    _content = await _repo.content();
    notifyListeners();
  }

  Future<void> rateVenue(String bookingId, int rating, String? feedback) async {
    _swap(await _repo.rateVenue(bookingId, rating, feedback));
  }

  Future<void> markNotificationRead(String id) async {
    await _repo.markNotificationRead(id);
    _notifications = await _repo.notifications();
    notifyListeners();
  }

  void _swap(Booking next) {
    final i = _bookings.indexWhere((b) => b.id == next.id);
    if (i != -1) _bookings = [..._bookings]..[i] = next;
    notifyListeners();
  }

  void _set(Loading s) {
    _status = s;
    _error = null;
    notifyListeners();
  }

  void _fail(Object e) {
    _status = Loading.failed;
    _error = e is Exception ? e.toString().replaceFirst('Exception: ', '') : '$e';
    notifyListeners();
  }
}
