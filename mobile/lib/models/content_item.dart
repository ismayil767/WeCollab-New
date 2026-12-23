import 'enums.dart';

class ContentItem {
  const ContentItem({
    required this.id,
    required this.bookingId,
    required this.type,
    required this.platform,
    required this.thumbnail,
    this.url,
    this.views = 0,
    this.reach = 0,
    this.likes = 0,
    this.comments = 0,
    this.saves = 0,
    this.shares = 0,
    this.approved = true,
    this.postedAt,
    this.campaignName = '',
    this.venueName = '',
  });

  final String id;
  final String bookingId;
  final ContentType type;
  final Platform platform;
  final String thumbnail;
  final String? url;
  final int views;
  final int reach;
  final int likes;
  final int comments;
  final int saves;
  final int shares;
  final bool approved;
  final DateTime? postedAt;
  final String campaignName;
  final String venueName;

  int get interactions => likes + comments + saves + shares;
  double get engagementRate =>
      views == 0 ? 0 : (interactions * 100 / views);
}
