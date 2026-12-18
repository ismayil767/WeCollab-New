/// An inbox item. `kind` picks the small badge on the avatar and the tone of
/// the action link, matching the Inbox frames.
enum InboxKind {
  changeRequested,
  newTimes,
  contentFound,
  invited,
  accepted,
  rated,
  declined,
  reminder,
  system,
}

extension InboxKindView on InboxKind {
  bool get needsAction => switch (this) {
        InboxKind.changeRequested ||
        InboxKind.newTimes ||
        InboxKind.invited =>
          true,
        _ => false,
      };
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.venueName,
    required this.title,
    required this.at,
    this.body,
    this.actionLabel,
    this.bookingId,
    this.campaignId,
    this.read = false,
  });

  final String id;
  final InboxKind kind;

  /// Bold leading name, e.g. "Sahil Rooftop".
  final String venueName;

  /// The rest of the headline, e.g. "asked for a change".
  final String title;
  final DateTime at;
  final String? body;

  /// Purple link under the body, e.g. "Pick a time".
  final String? actionLabel;
  final String? bookingId;
  final String? campaignId;
  final bool read;

  AppNotification markRead() => AppNotification(
        id: id,
        kind: kind,
        venueName: venueName,
        title: title,
        at: at,
        body: body,
        actionLabel: actionLabel,
        bookingId: bookingId,
        campaignId: campaignId,
        read: true,
      );
}
