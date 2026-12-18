import 'campaign.dart';
import 'content_item.dart';
import 'enums.dart';

class BookingEvent {
  const BookingEvent({
    required this.kind,
    required this.title,
    required this.at,
    this.subtitle,
  });

  final String kind;
  final String title;
  final String? subtitle;
  final DateTime at;
}

class Booking {
  const Booking({
    required this.id,
    required this.campaign,
    required this.status,
    required this.appliedAt,
    this.message,
    this.suggestedSlots = const [],
    this.proposedSlots = const [],
    this.proposalNote,
    this.visitAt,
    this.guests = 1,
    this.expiresAt,
    this.contentDueAt,
    this.declineReason,
    this.cancelReason,
    this.needsConfirmation = false,
    this.invited = false,
    this.inviteNote,
    this.rating,
    this.feedback,
    this.content = const [],
    this.events = const [],
  });

  final String id;
  final Campaign campaign;
  final BookingStatus status;
  final DateTime appliedAt;
  final String? message;
  final List<DateTime> suggestedSlots;
  final List<DateTime> proposedSlots;
  final String? proposalNote;
  final DateTime? visitAt;
  final int guests;
  final DateTime? expiresAt;
  final DateTime? contentDueAt;
  final String? declineReason;
  final String? cancelReason;
  final bool needsConfirmation;
  final bool invited;
  final String? inviteNote;
  final int? rating;
  final String? feedback;
  final List<ContentItem> content;
  final List<BookingEvent> events;

  bool get awaitingYou => proposedSlots.isNotEmpty || invited;

  int get deliverablesSubmitted => content.length;
  int get deliverablesRequired =>
      campaign.deliverables.fold(0, (sum, d) => sum + d.count);
  bool get deliverablesDone =>
      deliverablesSubmitted >= deliverablesRequired;

  Booking copyWith({
    BookingStatus? status,
    DateTime? visitAt,
    List<DateTime>? suggestedSlots,
    List<DateTime>? proposedSlots,
    DateTime? contentDueAt,
    List<ContentItem>? content,
    List<BookingEvent>? events,
    int? rating,
    String? feedback,
    String? cancelReason,
    bool? invited,
  }) {
    return Booking(
      id: id,
      campaign: campaign,
      status: status ?? this.status,
      appliedAt: appliedAt,
      message: message,
      suggestedSlots: suggestedSlots ?? this.suggestedSlots,
      proposedSlots: proposedSlots ?? this.proposedSlots,
      proposalNote: proposalNote,
      visitAt: visitAt ?? this.visitAt,
      guests: guests,
      expiresAt: expiresAt,
      contentDueAt: contentDueAt ?? this.contentDueAt,
      declineReason: declineReason,
      cancelReason: cancelReason ?? this.cancelReason,
      needsConfirmation: needsConfirmation,
      invited: invited ?? this.invited,
      inviteNote: inviteNote,
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      content: content ?? this.content,
      events: events ?? this.events,
    );
  }
}
