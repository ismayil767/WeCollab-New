enum AppNotificationKind { accepted, declined, invite, reminder, proposal, content, system }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.bookingId,
    this.campaignId,
    this.read = false,
  });

  final String id;
  final AppNotificationKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String? bookingId;
  final String? campaignId;
  final bool read;

  AppNotification markRead() => AppNotification(
        id: id,
        kind: kind,
        title: title,
        body: body,
        at: at,
        bookingId: bookingId,
        campaignId: campaignId,
        read: true,
      );
}
