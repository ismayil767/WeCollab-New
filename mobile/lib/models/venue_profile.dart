import 'campaign.dart';
import 'venue.dart';

class VenueReview {
  const VenueReview({
    required this.creator,
    required this.rating,
    required this.quote,
    required this.campaign,
    this.at,
  });

  final String creator;
  final int rating;
  final String quote;
  final String campaign;
  final DateTime? at;
}

class VenueLocation {
  const VenueLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
  });

  final String id;
  final String name;
  final String address;
  final String city;
}

/// Everything the Venue profile screen shows: the venue, where it is, what it
/// is running now, and what creators who've been there said.
class VenueProfile {
  const VenueProfile({
    required this.venue,
    this.website,
    this.instagram,
    this.cover,
    this.locations = const [],
    this.campaigns = const [],
    this.reviews = const [],
    this.blocked = false,
  });

  final Venue venue;
  final String? website;
  final String? instagram;
  final String? cover;
  final List<VenueLocation> locations;
  final List<Campaign> campaigns;
  final List<VenueReview> reviews;
  final bool blocked;
}
