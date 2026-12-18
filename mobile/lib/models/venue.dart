/// What a creator sees of a business: the brand plus the location they'd visit.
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
    this.lat,
    this.lng,
    this.openingHours = const [],
  });

  final String id;
  final String name;
  final String category;
  final String district;
  final String address;
  final String? logo;
  final String? about;
  final double rating;
  final int collabs;
  final double? lat;
  final double? lng;
  final List<OpeningHours> openingHours;

  String get shortLabel => '$name · $district';
}

class OpeningHours {
  const OpeningHours({
    required this.day,
    this.open = '09:00',
    this.close = '22:00',
    this.closed = false,
  });

  final String day;
  final String open;
  final String close;
  final bool closed;

  String get label => closed ? 'Closed' : '$open – $close';
}
