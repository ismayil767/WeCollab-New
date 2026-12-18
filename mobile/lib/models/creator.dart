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
    );
  }

  factory Creator.fromJson(Map<String, dynamic> j) => Creator(
        id: '${j['id']}',
        name: j['name'] as String? ?? '',
        handle: j['handle'] as String? ?? '',
        avatar: j['avatarUrl'] as String?,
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
      );
}
