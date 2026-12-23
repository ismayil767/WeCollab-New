class Review {
  const Review({
    required this.venueName,
    required this.rating,
    required this.quote,
    required this.campaignName,
    required this.at,
  });

  final String venueName;
  final int rating;
  final String quote;
  final String campaignName;
  final DateTime at;

  String get initials => venueName
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}
