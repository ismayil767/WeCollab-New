import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/enums.dart';
import '../models/notification.dart';
import '../models/review.dart';
import '../models/venue.dart';

/// Content mirrors the creator app frames in Figma, so the running app reads
/// like the comps.

DateTime _d(int days, [int hour = 19, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour, minute);
}

DateTime _hoursAgo(int hours) =>
    DateTime.now().subtract(Duration(hours: hours));

const kDistricts = [
  'Old City',
  'Nasimi',
  'Sabail',
  'Yasamal',
  'Narimanov',
  'Nizami',
];

const kCategories = [
  'Food & Drink',
  'Coffee & Dessert',
  'Local & City guide',
  'Nightlife & Events',
  'Beauty & Wellness',
  'Travel',
];

/// The round tiles above the feed.
const kQuickFilters = [
  'Restaurants',
  'Brunch',
  'Bars',
  'Cafés',
  'Spa',
];

final venueCupCup = const Venue(
  id: 'v-cupcup',
  name: 'CupCup Port Baku',
  category: 'Café',
  district: 'Nasimi',
  address: 'Neftchilar Ave 151',
  about:
      'A cozy specialty coffee spot known for pistachio lattes. Come for '
      'brunch and show us your favourite dish.',
  rating: 4.8,
  collabs: 42,
  distanceKm: 1.2,
  opensAt: '09:00',
  closesAt: '23:00',
);

final venueLunaveer = const Venue(
  id: 'v-lunaveer',
  name: 'Lunaveer',
  category: 'Restaurant',
  district: 'Old City',
  address: 'Qala street 14',
  about:
      'A candlelit dining room inside the old walls. Seasonal plates and a '
      'short natural wine list.',
  rating: 4.7,
  collabs: 28,
  distanceKm: 4.0,
  opensAt: '12:00',
  closesAt: '00:00',
);

final venueSahil = const Venue(
  id: 'v-sahil',
  name: 'Sahil Rooftop',
  category: 'Bar',
  district: 'Sabail',
  address: 'Neftchilar Ave 32',
  about: 'Sunset drinks over the boulevard, eight floors up.',
  rating: 4.6,
  collabs: 19,
  distanceKm: 2.1,
  opensAt: '16:00',
  closesAt: '02:00',
);

final venueNar = const Venue(
  id: 'v-nar',
  name: 'Nar Restaurant',
  category: 'Restaurant',
  district: 'Nizami',
  address: 'Fountain Square 7',
  about: 'A modern Azerbaijani tasting menu, built around the open fire.',
  rating: 4.9,
  collabs: 36,
  distanceKm: 3.4,
  opensAt: '12:00',
  closesAt: '23:00',
);

final venueBeanThere = const Venue(
  id: 'v-beanthere',
  name: 'Bean There',
  category: 'Café',
  district: 'Yasamal',
  address: 'Sharifzadeh street 3',
  about: 'A small neighbourhood roastery with a cake counter.',
  rating: 4.5,
  collabs: 12,
  distanceKm: 0.8,
  opensAt: '08:00',
  closesAt: '21:00',
);

final venueNarSpa = const Venue(
  id: 'v-narspa',
  name: 'Nar Spa',
  category: 'Spa',
  district: 'Narimanov',
  address: 'Heydar Aliyev Ave 60',
  about: 'Hammam, pool and a quiet tea room.',
  rating: 4.8,
  collabs: 21,
  distanceKm: 5.4,
  opensAt: '10:00',
  closesAt: '22:00',
);

final venueBloomBean = const Venue(
  id: 'v-bloom',
  name: 'Bloom & Bean',
  category: 'Café',
  district: 'Nasimi',
  address: 'Rashid Behbudov 41',
  about: 'Flowers at the front, coffee at the back.',
  rating: 4.6,
  collabs: 9,
  distanceKm: 1.9,
  opensAt: '08:30',
  closesAt: '20:00',
);

final mockCreator = Creator(
  id: 'c-aysel',
  name: 'Aysel Mammadova',
  handle: 'ayselchick',
  age: 26,
  bio:
      'Brunch spots, coffee and honest reviews around Baku. Short, warm Reels '
      'with real food sounds.',
  city: 'Baku',
  verified: true,
  followers: 12400,
  reach30d: 98400,
  avgViews: 14200,
  engagementRate: 6.4,
  instagram: 'ayselchick',
  tiktok: 'aysel.eats',
  categories: const ['Food & lifestyle'],
  interests: const [
    'Food & Drink',
    'Coffee & Dessert',
    'Local & City guide',
    'Nightlife & Events',
  ],
  portfolio: const [
    'assets/img/content/1.jpg',
    'assets/img/content/2.jpg',
    'assets/img/content/3.jpg',
    'assets/img/content/4.jpg',
    'assets/img/content/5.jpg',
    'assets/img/content/6.jpg',
  ],
  collabsCompleted: 14,
  rating: 4.9,
  completionRate: 92,
  memberSince: DateTime(2026, 9, 1),
  email: 'aysel@example.com',
  reviews: [
    Review(
      venueName: 'CupCup Port Baku',
      rating: 5,
      quote:
          'Great energy and lovely content. The Reel came out beautifully.',
      campaignName: 'Brunch for two',
      at: DateTime(2026, 12, 10),
    ),
    Review(
      venueName: 'Nar Spa',
      rating: 5,
      quote: 'On time, friendly, and the photos were spot on.',
      campaignName: 'Spa afternoon',
      at: DateTime(2026, 11, 22),
    ),
  ],
);

const _reel = Deliverable(
  count: 1,
  type: ContentType.reel,
  platform: Platform.instagram,
);
const _twoStories = Deliverable(
  count: 2,
  type: ContentType.story,
  platform: Platform.instagram,
);
const _threeStories = Deliverable(
  count: 3,
  type: ContentType.story,
  platform: Platform.instagram,
);

final mockCampaigns = <Campaign>[
  Campaign(
    id: 'cmp-brunch',
    name: 'Brunch for two',
    venue: venueCupCup,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Brunch for two, drinks included',
    details:
        'A cozy specialty coffee spot known for pistachio lattes. Come for '
        'brunch and show us your favourite dish.',
    cover: 'assets/img/hero/1.jpg',
    gallery: const [
      'assets/img/hero/1.jpg',
      'assets/img/content/2.jpg',
      'assets/img/content/3.jpg',
    ],
    deliverables: const [_reel, _twoStories],
    categories: const ['Food & Drink', 'Coffee & Dessert'],
    creatorsNeeded: 3,
    spotsTaken: 1,
    guestsAllowed: 2,
    endDate: DateTime(2027, 1, 31),
    matchScore: 94,
    postedAt: _hoursAgo(30),
    perk: 'Brunch for two, drinks included',
    perkWorth: 'Worth up to 80 AZN',
    guestNote: 'Bring a friend to film with',
    tagHandle: '@cupcup.baku',
    venueNote:
        "Ask for Leyla at the counter, she'll set up your table by the window.",
  ),
  Campaign(
    id: 'cmp-nye',
    name: "New Year's Eve dinner for two",
    venue: venueLunaveer,
    type: CampaignType.paid,
    status: CampaignStatus.active,
    offerSummary: 'Set menu for two plus a 150 AZN fee',
    details:
        'Our last service of the year, candles on every table. We want one '
        'Reel that captures the room and three Stories across the night.',
    cover: 'assets/img/hero/2.jpg',
    deliverables: const [_reel, _threeStories],
    categories: const ['Food & Drink', 'Nightlife & Events'],
    creatorsNeeded: 4,
    spotsTaken: 2,
    fee: 150,
    guestsAllowed: 2,
    endDate: DateTime(2026, 12, 31),
    matchScore: 88,
    postedAt: _hoursAgo(50),
    perk: 'Set menu for two, wine pairing included',
    perkWorth: 'Worth up to 220 AZN',
    guestNote: 'Bring a plus one',
    tagHandle: '@lunaveer',
    daysLabel: '31 Dec only',
    bookAheadLabel: 'At least 5 days',
    venueNote: 'Arrive before 20:00 so we can seat you by the window.',
  ),
  Campaign(
    id: 'cmp-aperitif',
    name: 'Sunset aperitif',
    venue: venueSahil,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Two cocktails and a snack board',
    details:
        'Come up for golden hour. We are after two Stories that show the view '
        'and the glassware.',
    cover: 'assets/img/hero/3.jpg',
    deliverables: const [_twoStories],
    categories: const ['Nightlife & Events'],
    creatorsNeeded: 6,
    spotsTaken: 2,
    guestsAllowed: 2,
    matchScore: 76,
    postedAt: _hoursAgo(72),
    perk: 'Two cocktails and a snack board',
    perkWorth: 'Worth up to 60 AZN',
    tagHandle: '@sahil.rooftop',
    daysLabel: 'Sun to Thu',
  ),
  Campaign(
    id: 'cmp-tasting',
    name: 'Tasting menu for two',
    venue: venueNar,
    type: CampaignType.hybrid,
    status: CampaignStatus.active,
    offerSummary: 'Seven-course tasting menu plus a 90 AZN fee',
    details:
        'Seven courses off the open fire. We would like one Reel for '
        'Instagram and one TikTok in your own voice.',
    cover: 'assets/img/hero/4.jpg',
    deliverables: const [
      _reel,
      Deliverable(
        count: 1,
        type: ContentType.video,
        platform: Platform.tiktok,
      ),
    ],
    categories: const ['Food & Drink'],
    creatorsNeeded: 3,
    spotsTaken: 2,
    fee: 90,
    guestsAllowed: 2,
    matchScore: 81,
    postedAt: _hoursAgo(20),
    perk: 'Seven-course tasting menu for two',
    perkWorth: 'Worth up to 260 AZN',
    guestNote: 'Bring a friend to film with',
    tagHandle: '@nar.restaurant',
    bookAheadLabel: 'At least 4 days',
  ),
  Campaign(
    id: 'cmp-coffee',
    name: 'Coffee and cake',
    venue: venueBeanThere,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Filter coffee and a slice, twice over',
    details:
        'A quiet roastery on a side street. Three Stories is all we ask, in '
        'daylight if you can.',
    cover: 'assets/img/hero/5.jpg',
    deliverables: const [_threeStories],
    categories: const ['Coffee & Dessert'],
    creatorsNeeded: 6,
    spotsTaken: 1,
    guestsAllowed: 2,
    matchScore: 72,
    postedAt: _hoursAgo(12),
    perk: 'Coffee and cake for two',
    perkWorth: 'Worth up to 40 AZN',
    tagHandle: '@beanthere.baku',
  ),
  Campaign(
    id: 'cmp-spa',
    name: 'Spa afternoon',
    venue: venueNarSpa,
    type: CampaignType.hybrid,
    status: CampaignStatus.active,
    offerSummary: 'Hammam and pool access plus a 60 AZN fee',
    details:
        'Three hours with hammam, pool and tea. Two Stories, no faces of '
        'other guests please.',
    cover: 'assets/img/misc/hotel.jpg',
    deliverables: const [_twoStories],
    categories: const ['Beauty & Wellness'],
    creatorsNeeded: 5,
    spotsTaken: 2,
    fee: 60,
    guestsAllowed: 1,
    matchScore: 69,
    postedAt: _hoursAgo(96),
    perk: 'Hammam, pool and tea room, three hours',
    perkWorth: 'Worth up to 140 AZN',
    tagHandle: '@nar.spa',
    daysLabel: 'Weekdays only',
    venueNote: 'Bring your own swimwear; slippers and towels are provided.',
  ),
  Campaign(
    id: 'cmp-weekend',
    name: 'Weekend brunch for two',
    venue: venueLunaveer,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Weekend brunch for two',
    details:
        'Saturdays and Sundays until two. One Reel that shows the courtyard '
        'would be perfect.',
    cover: 'assets/img/hero/6.jpg',
    deliverables: const [_reel, _twoStories],
    categories: const ['Food & Drink'],
    creatorsNeeded: 2,
    spotsTaken: 0,
    guestsAllowed: 2,
    matchScore: 90,
    postedAt: _hoursAgo(2),
    perk: 'Weekend brunch for two',
    perkWorth: 'Worth up to 95 AZN',
    guestNote: 'Bring a friend to film with',
    tagHandle: '@lunaveer',
    daysLabel: 'Sat and Sun',
  ),
];

Campaign _byId(String id) => mockCampaigns.firstWhere((c) => c.id == id);

final mockBookings = <Booking>[
  // Applied
  Booking(
    id: 'bk-weekend',
    campaign: _byId('cmp-weekend'),
    status: BookingStatus.applied,
    appliedAt: _hoursAgo(2),
    invited: true,
    inviteNote:
        'We loved your coffee Reels. Come try our weekend brunch on us.',
    suggestedSlots: [_d(4, 11, 30), _d(5, 12, 0)],
    expiresAt: _d(5, 23, 59),
  ),
  Booking(
    id: 'bk-spa',
    campaign: _byId('cmp-spa'),
    status: BookingStatus.applied,
    appliedAt: _d(-2, 14, 10),
    suggestedSlots: [_d(3, 15, 0), _d(6, 11, 0)],
    proposedSlots: [_d(2, 12, 30), _d(8, 11, 0)],
    proposalNote: 'Those two are booked out. Would either of these work?',
    expiresAt: _d(4, 23, 59),
  ),
  Booking(
    id: 'bk-brunch',
    campaign: _byId('cmp-brunch'),
    status: BookingStatus.applied,
    appliedAt: _hoursAgo(6),
    suggestedSlots: [_d(3, 11, 0), _d(5, 13, 30)],
    guests: 2,
    message: 'I would love to film the pistachio latte in morning light.',
    expiresAt: _d(6, 23, 59),
  ),

  // Upcoming
  Booking(
    id: 'bk-upcoming',
    campaign: _byId('cmp-aperitif'),
    status: BookingStatus.upcoming,
    appliedAt: _d(-6, 10, 0),
    visitAt: _d(1, 11, 0),
    guests: 2,
    contentDueAt: _d(6, 23, 59),
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-6, 10, 0)),
      BookingEvent(
        kind: 'accepted',
        title: 'Sahil Rooftop accepted',
        at: _d(-5, 9, 20),
      ),
    ],
  ),

  // In progress
  Booking(
    id: 'bk-inprogress',
    campaign: _byId('cmp-nye'),
    status: BookingStatus.inProgress,
    appliedAt: _d(-12, 10, 0),
    visitAt: _d(-2, 20, 0),
    guests: 2,
    contentDueAt: _d(3, 23, 59),
    content: [
      ContentItem(
        id: 'ct-1',
        bookingId: 'bk-inprogress',
        type: ContentType.story,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/7.jpg',
        views: 4200,
        likes: 310,
        postedAt: _d(-1, 21, 0),
        campaignName: "New Year's Eve dinner for two",
        venueName: 'Lunaveer',
      ),
    ],
    events: [
      BookingEvent(
        kind: 'visited',
        title: 'You visited Lunaveer',
        at: _d(-2, 20, 0),
      ),
    ],
  ),
  Booking(
    id: 'bk-changes',
    campaign: _byId('cmp-aperitif'),
    status: BookingStatus.inProgress,
    appliedAt: _d(-14, 10, 0),
    visitAt: _d(-5, 18, 30),
    guests: 1,
    contentDueAt: _d(-1, 23, 59),
    needsConfirmation: true,
    content: [
      ContentItem(
        id: 'ct-2',
        bookingId: 'bk-changes',
        type: ContentType.reel,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/8.jpg',
        views: 18200,
        likes: 1240,
        approved: false,
        postedAt: _d(-2, 19, 0),
        campaignName: 'Sunset aperitif',
        venueName: 'Sahil Rooftop',
      ),
    ],
  ),
  Booking(
    id: 'bk-coffee',
    campaign: _byId('cmp-coffee'),
    status: BookingStatus.inProgress,
    appliedAt: _d(-9, 10, 0),
    visitAt: _d(-3, 10, 30),
    guests: 1,
    contentDueAt: _d(4, 23, 59),
  ),

  // Completed
  Booking(
    id: 'bk-done',
    campaign: _byId('cmp-tasting'),
    status: BookingStatus.completed,
    appliedAt: _d(-30, 10, 0),
    visitAt: _d(-21, 19, 0),
    guests: 2,
    contentDueAt: _d(-14, 23, 59),
    rating: 5,
    content: [
      ContentItem(
        id: 'ct-3',
        bookingId: 'bk-done',
        type: ContentType.reel,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/9.jpg',
        views: 31400,
        likes: 2180,
        comments: 94,
        saves: 410,
        postedAt: _d(-18, 18, 0),
        campaignName: 'Tasting menu for two',
        venueName: 'Nar Restaurant',
      ),
      ContentItem(
        id: 'ct-4',
        bookingId: 'bk-done',
        type: ContentType.video,
        platform: Platform.tiktok,
        thumbnail: 'assets/img/content/10.jpg',
        views: 52900,
        likes: 3900,
        comments: 160,
        postedAt: _d(-17, 12, 0),
        campaignName: 'Tasting menu for two',
        venueName: 'Nar Restaurant',
      ),
    ],
  ),

  // Archived
  Booking(
    id: 'bk-declined',
    campaign: _byId('cmp-coffee'),
    status: BookingStatus.declined,
    appliedAt: _d(-16, 10, 0),
    declineReason: "Dates don't work",
  ),
];

final mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n-1',
    kind: InboxKind.changeRequested,
    venueName: 'Sahil Rooftop',
    title: 'asked for a change',
    body: 'Could you add @sahil.rooftop to the Reel caption?',
    actionLabel: 'Fix by ${_weekdayShort(_d(2))} ${_d(2).day} '
        '${_monthShort(_d(2))}',
    at: _hoursAgo(2),
    bookingId: 'bk-changes',
  ),
  AppNotification(
    id: 'n-2',
    kind: InboxKind.newTimes,
    venueName: 'Lunaveer',
    title: 'suggested new times',
    body: 'Sun 20 Dec, 12:30 or Sat 26 Dec, 11:00',
    actionLabel: 'Pick a time',
    at: _hoursAgo(3),
    bookingId: 'bk-spa',
  ),
  AppNotification(
    id: 'n-3',
    kind: InboxKind.contentFound,
    venueName: 'CupCup Port Baku',
    title: 'found your Story',
    body: '1 of 3 delivered',
    at: _hoursAgo(5),
    read: true,
    bookingId: 'bk-inprogress',
  ),
  AppNotification(
    id: 'n-4',
    kind: InboxKind.invited,
    venueName: 'Bloom & Bean',
    title: 'invited you',
    body: 'Loved your coffee Reels. Come try our new weekend brunch',
    actionLabel: 'View invite',
    at: _hoursAgo(12),
    bookingId: 'bk-weekend',
  ),
  AppNotification(
    id: 'n-5',
    kind: InboxKind.accepted,
    venueName: 'Nar Spa',
    title: 'accepted your application',
    body: 'Visit Sat 19 Dec, 11:00',
    at: _hoursAgo(26),
    read: true,
    bookingId: 'bk-upcoming',
  ),
  AppNotification(
    id: 'n-6',
    kind: InboxKind.rated,
    venueName: 'CupCup Port Baku',
    title: 'rated you',
    body: 'Great energy and lovely content.',
    at: _d(-8, 16, 0),
    read: true,
  ),
  AppNotification(
    id: 'n-7',
    kind: InboxKind.declined,
    venueName: 'Bluebake',
    title: 'declined your application',
    body: "Dates don't work",
    at: _d(-15, 11, 0),
    read: true,
  ),
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _weekdayShort(DateTime d) => _weekdays[d.weekday - 1];
String _monthShort(DateTime d) => _months[d.month - 1];

final mockContent = <ContentItem>[
  for (final b in mockBookings) ...b.content,
];

final mockVenues = <Venue>[
  venueCupCup,
  venueLunaveer,
  venueSahil,
  venueNar,
  venueBeanThere,
  venueNarSpa,
  venueBloomBean,
];
