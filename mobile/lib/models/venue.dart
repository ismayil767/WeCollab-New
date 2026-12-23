/// What a creator sees of a business: the brand plus the place they'd visit.
class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.address,
    this.logo,
    this.about,
    this.rating = 0,
    this.collabs = 0,
    this.distanceKm,
    this.opensAt = '09:00',
    this.closesAt = '23:00',
    this.openToday = true,
  });

  final String id;
  final String name;
  final String category;
  final String district;
  final String address;
  final String? logo;
  final String? about;
  final double rating;

  /// How many collabs the venue has run on WeCollab.
  final int collabs;
  final double? distanceKm;
  final String opensAt;
  final String closesAt;
  final bool openToday;

  String get shortLabel => '$name · $district';

  String get distanceLabel =>
      distanceKm == null ? district : '${distanceKm!.toStringAsFixed(1)} km';

  /// "CupCup · 1.2 km", the second line on a feed card.
  String get metaLabel =>
      distanceKm == null ? name : '$name · ${distanceKm!.toStringAsFixed(1)} km';

  String get hoursLabel =>
      openToday ? 'Open today · $opensAt to $closesAt' : 'Closed today';

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}
