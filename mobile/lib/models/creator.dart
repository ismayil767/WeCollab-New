import '../data/media.dart';
import 'review.dart';

class Creator {
  const Creator({
    required this.id,
    required this.name,
    required this.handle,
    this.avatar,
    this.bio,
    this.city = 'Baku',
    this.verified = true,
    this.followers = 0,
    this.reach30d = 0,
    this.avgViews = 0,
    this.engagementRate = 0,
    this.instagram,
    this.tiktok,
    this.categories = const [],
    this.collabsCompleted = 0,
    this.collabsCancelled = 0,
    this.noShows = 0,
    this.rating = 0,
    this.email = '',
    this.phone,
    this.age,
    this.interests = const [],
    this.portfolio = const [],
    this.reviews = const [],
    this.completionRate = 0,
    this.memberSince,
    this.reviewStatus = 'Approved',
    this.reviewNote,
    this.emailVerified = true,
    this.language = 'en',
  });

  final String id;
  final String name;
  final String handle;
  final String? avatar;
  final String? bio;
  final String city;
  final bool verified;
  final int followers;
  final int reach30d;
  final int avgViews;
  final double engagementRate;
  final String? instagram;
  final String? tiktok;
  final List<String> categories;
  final int collabsCompleted;
  final int collabsCancelled;
  final int noShows;
  final double rating;
  final String email;
  final String? phone;
  final int? age;

  /// The chips on the Interests card.
  final List<String> interests;

  /// Image paths for the Portfolio grid.
  final List<String> portfolio;
  final List<Review> reviews;

  /// 0–100, shown as "92% Completed".
  final int completionRate;
  final DateTime? memberSince;

  /// Pending, Approved or Refused — the outcome of the profile review.
  final String reviewStatus;
  final String? reviewNote;
  final bool emailVerified;
  final String language;

  bool get isPending => reviewStatus == 'Pending';
  bool get isRefused => reviewStatus == 'Refused';

  String get firstName => name.split(' ').first;

  Creator copyWith({
    String? name,
    String? handle,
    String? bio,
    String? city,
    String? avatar,
    String? instagram,
    String? tiktok,
    List<String>? categories,
    String? email,
    String? phone,
    List<String>? interests,
    List<String>? portfolio,
    String? language,
    String? reviewStatus,
    String? reviewNote,
  }) {
    return Creator(
      id: id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      verified: verified,
      followers: followers,
      reach30d: reach30d,
      avgViews: avgViews,
      engagementRate: engagementRate,
      instagram: instagram ?? this.instagram,
      tiktok: tiktok ?? this.tiktok,
      categories: categories ?? this.categories,
      collabsCompleted: collabsCompleted,
      collabsCancelled: collabsCancelled,
      noShows: noShows,
      rating: rating,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age,
      interests: interests ?? this.interests,
      portfolio: portfolio ?? this.portfolio,
      reviews: reviews,
      completionRate: completionRate,
      memberSince: memberSince,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      reviewNote: reviewNote ?? this.reviewNote,
      emailVerified: emailVerified,
      language: language ?? this.language,
    );
  }

  factory Creator.fromJson(Map<String, dynamic> j) => Creator(
        id: '${j['id']}',
        name: j['name'] as String? ?? '',
        handle: j['handle'] as String? ?? '',
        avatar: resolveMedia(j['avatarUrl'] as String?),
        bio: j['bio'] as String?,
        city: j['city'] as String? ?? 'Baku',
        verified: j['verified'] as bool? ?? true,
        followers: (j['followers'] as num?)?.toInt() ?? 0,
        reach30d: (j['reach30d'] as num?)?.toInt() ?? 0,
        avgViews: (j['avgViews'] as num?)?.toInt() ?? 0,
        engagementRate: (j['engagementRate'] as num?)?.toDouble() ?? 0,
        instagram: j['instagram'] as String?,
        tiktok: j['tikTok'] as String? ?? j['tiktok'] as String?,
        categories: (j['categories'] as String? ?? '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        collabsCompleted: (j['collabsCompleted'] as num?)?.toInt() ?? 0,
        collabsCancelled: (j['collabsCancelled'] as num?)?.toInt() ?? 0,
        noShows: (j['noShows'] as num?)?.toInt() ?? 0,
        rating: (j['rating'] as num?)?.toDouble() ?? 0,
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String?,
        interests: (j['interests'] as List? ?? const [])
            .map((e) => '$e')
            .toList(),
        portfolio: (j['portfolio'] as List? ?? const [])
            .map((e) => resolveMedia('$e'))
            .whereType<String>()
            .toList(),
        reviews: (j['reviews'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((r) => Review(
                  venueName: r['venueName'] as String? ?? '',
                  rating: (r['rating'] as num?)?.toInt() ?? 0,
                  quote: r['quote'] as String? ?? '',
                  campaignName: r['campaignName'] as String? ?? '',
                  at: DateTime.tryParse('${r['at']}')?.toLocal() ??
                      DateTime.now(),
                ))
            .toList(),
        completionRate: (j['completionRate'] as num?)?.toInt() ?? 0,
        memberSince: DateTime.tryParse('${j['memberSince']}')?.toLocal(),
        reviewStatus: j['reviewStatus'] as String? ?? 'Approved',
        reviewNote: j['reviewNote'] as String?,
        emailVerified: j['emailVerified'] as bool? ?? true,
        language: j['language'] as String? ?? 'en',
      );
}
