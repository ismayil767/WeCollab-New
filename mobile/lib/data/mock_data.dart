import '../models/booking.dart';
import '../models/campaign.dart';
import '../models/content_item.dart';
import '../models/creator.dart';
import '../models/enums.dart';
import '../models/notification.dart';
import '../models/venue.dart';

DateTime _d(int days, [int hour = 19, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour, minute);
}

const kDistricts = [
  'Nasimi',
  'Sabail',
  'Yasamal',
  'Narimanov',
  'Khatai',
  'Nizami',
];

const kCategories = [
  'Food',
  'Café',
  'Lifestyle',
  'Beauty',
  'Travel',
  'Fitness',
  'Nightlife',
];

const _hours = [
  OpeningHours(day: 'Mon', open: '08:00', close: '22:00'),
  OpeningHours(day: 'Tue', open: '08:00', close: '22:00'),
  OpeningHours(day: 'Wed', open: '08:00', close: '22:00'),
  OpeningHours(day: 'Thu', open: '08:00', close: '23:00'),
  OpeningHours(day: 'Fri', open: '08:00', close: '23:00'),
  OpeningHours(day: 'Sat', open: '09:00', close: '23:00'),
  OpeningHours(day: 'Sun', open: '09:00', close: '21:00'),
];

final venueCupCup = Venue(
  id: 'v-cupcup',
  name: 'CupCup',
  category: 'Café',
  district: 'Nasimi',
  address: '28 Nizami street, Baku',
  logo: 'assets/img/content/9.jpg',
  about:
      'A specialty coffee bar on Nizami street. Single-origin filter, house '
      'pastries and a small terrace that catches the afternoon sun.',
  rating: 4.8,
  collabs: 34,
  lat: 40.3777,
  lng: 49.8399,
  openingHours: _hours,
);

final venueFrambue = Venue(
  id: 'v-frambue',
  name: 'Frambue',
  category: 'Pastry',
  district: 'Sabail',
  address: '7 Istiglaliyyat street, Baku',
  logo: 'assets/img/hero/3.jpg',
  about:
      'Pastry atelier in the old city. Seasonal tarts, laminated doughs and a '
      'dessert box that changes every month.',
  rating: 4.9,
  collabs: 18,
  lat: 40.3669,
  lng: 49.8355,
  openingHours: _hours,
);

final venueGelato = Venue(
  id: 'v-gelato',
  name: 'Gelato Bar',
  category: 'Dessert',
  district: 'Yasamal',
  address: '31 Sharifzadeh street, Baku',
  logo: 'assets/img/hero/1.jpg',
  about:
      'Small-batch gelato churned every morning. Twelve flavours on rotation '
      'and a pistachio that sells out by seven.',
  rating: 4.7,
  collabs: 22,
  lat: 40.3933,
  lng: 49.8180,
  openingHours: _hours,
);

final venueLunaveer = Venue(
  id: 'v-lunaveer',
  name: 'Lunaveer',
  category: 'Restaurant',
  district: 'Sabail',
  address: '153 Neftchilar Avenue, Baku',
  logo: 'assets/img/hero/5.jpg',
  about:
      'Caspian-facing dining room with an open kitchen. Set menus at sunset '
      'and a wine list built around Georgian producers.',
  rating: 4.6,
  collabs: 41,
  lat: 40.3720,
  lng: 49.8590,
  openingHours: _hours,
);

final venueSalt = Venue(
  id: 'v-salt',
  name: 'Salt Concept',
  category: 'Concept store',
  district: 'Nasimi',
  address: '12 Rasul Rza street, Baku',
  logo: 'assets/img/hero/4.jpg',
  about:
      'Concept store for homeware and small-batch design. Ceramics, candles '
      'and a coffee counter at the back.',
  rating: 4.5,
  collabs: 9,
  lat: 40.3795,
  lng: 49.8435,
  openingHours: _hours,
);

final venueCaspianSpa = Venue(
  id: 'v-spa',
  name: 'Caspian Spa',
  category: 'Hotel & spa',
  district: 'Narimanov',
  address: '2 Heydar Aliyev Avenue, Baku',
  logo: 'assets/img/misc/hotel.jpg',
  about:
      'Hammam, pool and treatment rooms on the top floor of the Caspian hotel, '
      'open to day guests.',
  rating: 4.8,
  collabs: 27,
  lat: 40.4093,
  lng: 49.8671,
  openingHours: _hours,
);

final mockCreator = Creator(
  id: 'c-1',
  name: 'Leyla Karimova',
  handle: 'leyla.cafe',
  avatar: 'assets/img/creators/3.jpg',
  bio:
      'Food and coffee in Baku. I shoot slow mornings, new openings and the '
      'kind of dessert that deserves a second trip.',
  city: 'Baku',
  followers: 18400,
  reach30d: 93800,
  avgViews: 34900,
  engagementRate: 6.4,
  instagram: 'leyla.cafe',
  tiktok: 'leyla.cafe',
  categories: ['Food', 'Café', 'Lifestyle'],
  collabsCompleted: 23,
  collabsCancelled: 1,
  noShows: 0,
  rating: 4.9,
  email: 'leyla@wecollab.az',
  phone: '+994 50 380 4565',
);

final mockCampaigns = <Campaign>[
  Campaign(
    id: 'cmp-1',
    name: 'Coffee and cake for two',
    venue: venueCupCup,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Two filter coffees and a slice of cake, on the house',
    details:
        'Come in any afternoon and try the new winter menu. We would love '
        'warm, natural light footage of the pour-over bar and the pistachio '
        'cake. Tag the venue and the district.',
    cover: 'assets/img/content/9.jpg',
    gallery: [
      'assets/img/content/9.jpg',
      'assets/img/hero/7.jpg',
      'assets/img/content/2.jpg',
    ],
    deliverables: [
      Deliverable(count: 1, type: ContentType.reel, platform: Platform.instagram),
      Deliverable(count: 2, type: ContentType.story, platform: Platform.instagram),
    ],
    categories: ['Food', 'Café'],
    creatorsNeeded: 4,
    spotsTaken: 2,
    minFollowers: 5000,
    guestsAllowed: 2,
    endDate: _d(18),
    applicationDeadline: _d(6),
    contentDueDays: 5,
    requirements: [
      'Instagram account public at the time of posting',
      'Visit on a weekday before 17:00',
      'Tag @cupcup.az and the location',
    ],
    matchScore: 94,
    postedAt: _d(-2, 10),
  ),
  Campaign(
    id: 'cmp-2',
    name: 'Dessert tasting box',
    venue: venueFrambue,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'A six-piece seasonal tasting box to take home',
    details:
        'Pick up the January box and show it being opened. We care most about '
        'the close-ups: the lamination, the glaze, the cut.',
    cover: 'assets/img/hero/3.jpg',
    gallery: ['assets/img/hero/3.jpg', 'assets/img/content/4.jpg'],
    deliverables: [
      Deliverable(count: 3, type: ContentType.story, platform: Platform.instagram),
    ],
    categories: ['Food'],
    creatorsNeeded: 3,
    spotsTaken: 1,
    minFollowers: 3000,
    guestsAllowed: 1,
    endDate: _d(11),
    applicationDeadline: _d(4),
    contentDueDays: 3,
    requirements: ['Pick up between 11:00 and 18:00', 'Tag @frambue.baku'],
    matchScore: 88,
    postedAt: _d(-1, 14),
  ),
  Campaign(
    id: 'cmp-3',
    name: 'Ice cream tasting for two',
    venue: venueGelato,
    type: CampaignType.hybrid,
    status: CampaignStatus.active,
    offerSummary: 'Six scoops for two, plus a ₼80 fee',
    details:
        'We are launching four winter flavours and want one strong Reel that '
        'shows the churn and the counter. Bring a friend.',
    cover: 'assets/img/hero/1.jpg',
    gallery: ['assets/img/hero/1.jpg', 'assets/img/content/6.jpg'],
    deliverables: [
      Deliverable(count: 1, type: ContentType.reel, platform: Platform.instagram),
      Deliverable(count: 1, type: ContentType.video, platform: Platform.tiktok),
    ],
    tiers: [
      OfferTier(platform: Platform.instagram, minFollowers: 10000, reward: 'Six scoops for two', fee: 80),
      OfferTier(platform: Platform.instagram, minFollowers: 25000, reward: 'Six scoops for two', fee: 140),
    ],
    categories: ['Food', 'Lifestyle'],
    creatorsNeeded: 2,
    spotsTaken: 0,
    minFollowers: 10000,
    fee: 80,
    guestsAllowed: 2,
    endDate: _d(24),
    applicationDeadline: _d(9),
    contentDueDays: 7,
    requirements: [
      'At least 10k followers on Instagram',
      'Cross-post the Reel to TikTok',
    ],
    matchScore: 81,
    postedAt: _d(-3, 9),
  ),
  Campaign(
    id: 'cmp-4',
    name: 'Sunset dinner for two',
    venue: venueLunaveer,
    type: CampaignType.paid,
    status: CampaignStatus.active,
    offerSummary: 'Five-course sunset menu for two, plus a ₼250 fee',
    details:
        'Our sunset seating runs from 17:30. We want the room, the sea and '
        'two or three dishes — not the whole menu.',
    cover: 'assets/img/hero/5.jpg',
    gallery: [
      'assets/img/hero/5.jpg',
      'assets/img/content/1.jpg',
      'assets/img/content/8.jpg',
    ],
    deliverables: [
      Deliverable(count: 1, type: ContentType.reel, platform: Platform.instagram),
      Deliverable(count: 3, type: ContentType.story, platform: Platform.instagram),
      Deliverable(count: 1, type: ContentType.post, platform: Platform.instagram),
    ],
    categories: ['Food', 'Lifestyle', 'Nightlife'],
    creatorsNeeded: 2,
    spotsTaken: 1,
    minFollowers: 15000,
    fee: 250,
    guestsAllowed: 2,
    endDate: _d(30),
    applicationDeadline: _d(12),
    contentDueDays: 6,
    requirements: [
      'At least 15k followers',
      'Booking confirmed at least 48 hours ahead',
      'No competing restaurant content for 7 days',
    ],
    matchScore: 72,
    postedAt: _d(-5, 16),
  ),
  Campaign(
    id: 'cmp-5',
    name: 'Branded tumbler set',
    venue: venueSalt,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'A two-piece ceramic tumbler set to keep',
    details:
        'Collect the set in store and show it in use at home. Soft, natural '
        'light. No studio shots, please.',
    cover: 'assets/img/hero/4.jpg',
    gallery: ['assets/img/hero/4.jpg', 'assets/img/content/5.jpg'],
    deliverables: [
      Deliverable(count: 3, type: ContentType.story, platform: Platform.instagram),
    ],
    categories: ['Lifestyle'],
    creatorsNeeded: 5,
    spotsTaken: 4,
    minFollowers: 2000,
    guestsAllowed: 1,
    endDate: _d(8),
    applicationDeadline: _d(3),
    contentDueDays: 5,
    requirements: ['Collect in store within 7 days of being accepted'],
    matchScore: 66,
    postedAt: _d(-6, 11),
  ),
  Campaign(
    id: 'cmp-6',
    name: 'Spa day for one',
    venue: venueCaspianSpa,
    type: CampaignType.barter,
    status: CampaignStatus.active,
    offerSummary: 'Hammam, pool and a 50-minute treatment',
    details:
        'A full afternoon pass. Filming is allowed in the pool area before '
        '15:00 only, when it is quiet.',
    cover: 'assets/img/misc/hotel.jpg',
    gallery: ['assets/img/misc/hotel.jpg', 'assets/img/hero/6.jpg'],
    deliverables: [
      Deliverable(count: 1, type: ContentType.reel, platform: Platform.instagram),
      Deliverable(count: 2, type: ContentType.story, platform: Platform.instagram),
    ],
    categories: ['Lifestyle', 'Beauty', 'Travel'],
    creatorsNeeded: 3,
    spotsTaken: 1,
    minFollowers: 8000,
    guestsAllowed: 1,
    endDate: _d(40),
    applicationDeadline: _d(20),
    contentDueDays: 7,
    requirements: [
      'Weekday visits only',
      'No filming of other guests',
    ],
    matchScore: 59,
    postedAt: _d(-8, 13),
  ),
];

Campaign _byId(String id) => mockCampaigns.firstWhere((c) => c.id == id);

final mockBookings = <Booking>[
  // Applied — waiting on the venue.
  Booking(
    id: 'bk-1',
    campaign: _byId('cmp-3'),
    status: BookingStatus.applied,
    appliedAt: _d(-1, 12),
    message: 'I shoot a lot of dessert — happy to do the churn close-ups.',
    suggestedSlots: [_d(4, 15), _d(5, 16, 30), _d(7, 14)],
    guests: 2,
    expiresAt: _d(5, 12),
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-1, 12)),
    ],
  ),
  // Applied with a counter-proposal from the venue — needs the creator.
  Booking(
    id: 'bk-2',
    campaign: _byId('cmp-2'),
    status: BookingStatus.applied,
    appliedAt: _d(-3, 10),
    message: 'Would love the January box.',
    suggestedSlots: [_d(2, 12), _d(3, 12)],
    proposedSlots: [_d(4, 11), _d(4, 17)],
    proposalNote: 'Those two days are fully booked — could either of these work?',
    guests: 1,
    expiresAt: _d(2, 10),
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-3, 10)),
      BookingEvent(
        kind: 'proposed',
        title: 'Frambue proposed new times',
        subtitle: 'Two alternatives for the pick-up',
        at: _d(-1, 9),
      ),
    ],
  ),
  // Invited by a venue.
  Booking(
    id: 'bk-3',
    campaign: _byId('cmp-4'),
    status: BookingStatus.applied,
    appliedAt: _d(-1, 18),
    invited: true,
    inviteNote:
        'We loved your Lunaveer story last spring — would you come back for '
        'the sunset menu?',
    expiresAt: _d(5, 18),
    guests: 2,
    events: [
      BookingEvent(
        kind: 'invited',
        title: 'Lunaveer invited you',
        subtitle: 'Sunset dinner for two',
        at: _d(-1, 18),
      ),
    ],
  ),
  // Upcoming — confirmed visit.
  Booking(
    id: 'bk-4',
    campaign: _byId('cmp-1'),
    status: BookingStatus.upcoming,
    appliedAt: _d(-6, 11),
    visitAt: _d(3, 15, 30),
    guests: 2,
    contentDueAt: _d(8, 23, 59),
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-6, 11)),
      BookingEvent(
        kind: 'accepted',
        title: 'CupCup accepted your application',
        subtitle: 'Visit confirmed',
        at: _d(-5, 9),
      ),
    ],
  ),
  // In progress — visited, deliverables due.
  Booking(
    id: 'bk-5',
    campaign: _byId('cmp-6'),
    status: BookingStatus.inProgress,
    appliedAt: _d(-16, 10),
    visitAt: _d(-3, 13),
    guests: 1,
    contentDueAt: _d(4, 23, 59),
    content: [
      ContentItem(
        id: 'ct-1',
        bookingId: 'bk-5',
        type: ContentType.story,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/3.jpg',
        url: 'https://instagram.com/stories/leyla.cafe/1',
        views: 8420,
        reach: 7100,
        likes: 310,
        comments: 24,
        saves: 68,
        shares: 41,
        postedAt: _d(-2, 20),
        campaignName: 'Spa day for one',
        venueName: 'Caspian Spa',
      ),
    ],
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-16, 10)),
      BookingEvent(kind: 'accepted', title: 'Caspian Spa accepted you', at: _d(-14, 11)),
      BookingEvent(kind: 'visited', title: 'Visit completed', at: _d(-3, 13)),
      BookingEvent(
        kind: 'content',
        title: 'You submitted 1 Story',
        at: _d(-2, 20),
      ),
    ],
  ),
  // Completed.
  Booking(
    id: 'bk-6',
    campaign: _byId('cmp-5'),
    status: BookingStatus.completed,
    appliedAt: _d(-40, 10),
    visitAt: _d(-33, 16),
    guests: 1,
    contentDueAt: _d(-28, 23, 59),
    rating: 5,
    feedback: 'Easy pick-up, lovely team.',
    content: [
      ContentItem(
        id: 'ct-2',
        bookingId: 'bk-6',
        type: ContentType.story,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/5.jpg',
        url: 'https://instagram.com/stories/leyla.cafe/2',
        views: 11200,
        reach: 9800,
        likes: 420,
        comments: 31,
        saves: 96,
        shares: 55,
        postedAt: _d(-31, 19),
        campaignName: 'Branded tumbler set',
        venueName: 'Salt Concept',
      ),
      ContentItem(
        id: 'ct-3',
        bookingId: 'bk-6',
        type: ContentType.story,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/7.jpg',
        views: 9600,
        reach: 8300,
        likes: 365,
        comments: 18,
        saves: 74,
        shares: 38,
        postedAt: _d(-31, 19),
        campaignName: 'Branded tumbler set',
        venueName: 'Salt Concept',
      ),
      ContentItem(
        id: 'ct-4',
        bookingId: 'bk-6',
        type: ContentType.story,
        platform: Platform.instagram,
        thumbnail: 'assets/img/content/10.jpg',
        views: 8900,
        reach: 7700,
        likes: 298,
        comments: 12,
        saves: 51,
        shares: 29,
        postedAt: _d(-30, 11),
        campaignName: 'Branded tumbler set',
        venueName: 'Salt Concept',
      ),
    ],
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-40, 10)),
      BookingEvent(kind: 'accepted', title: 'Salt Concept accepted you', at: _d(-38, 12)),
      BookingEvent(kind: 'visited', title: 'Visit completed', at: _d(-33, 16)),
      BookingEvent(kind: 'content', title: 'You submitted 3 Stories', at: _d(-31, 19)),
      BookingEvent(
        kind: 'completed',
        title: 'Collab completed',
        subtitle: 'Salt Concept rated you 5★',
        at: _d(-29, 10),
      ),
    ],
  ),
  // Archived — declined.
  Booking(
    id: 'bk-7',
    campaign: _byId('cmp-4'),
    status: BookingStatus.declined,
    appliedAt: _d(-54, 15),
    guests: 2,
    declineReason: 'All spots were taken',
    events: [
      BookingEvent(kind: 'applied', title: 'You applied', at: _d(-54, 15)),
      BookingEvent(
        kind: 'declined',
        title: 'Lunaveer declined',
        subtitle: 'All spots were taken',
        at: _d(-52, 9),
      ),
    ],
  ),
];

final mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n-1',
    kind: AppNotificationKind.invite,
    title: 'Lunaveer invited you',
    body: 'Sunset dinner for two — respond within 5 days.',
    at: _d(-1, 18),
    bookingId: 'bk-3',
  ),
  AppNotification(
    id: 'n-2',
    kind: AppNotificationKind.proposal,
    title: 'Frambue proposed new times',
    body: 'Two alternatives for the dessert box pick-up.',
    at: _d(-1, 9),
    bookingId: 'bk-2',
  ),
  AppNotification(
    id: 'n-3',
    kind: AppNotificationKind.reminder,
    title: 'Content due in 4 days',
    body: 'Caspian Spa — 1 Reel and 1 Story left to submit.',
    at: _d(-1, 8),
    bookingId: 'bk-5',
  ),
  AppNotification(
    id: 'n-4',
    kind: AppNotificationKind.accepted,
    title: 'CupCup accepted your application',
    body: 'Visit confirmed for your chosen slot.',
    at: _d(-5, 9),
    bookingId: 'bk-4',
    read: true,
  ),
  AppNotification(
    id: 'n-5',
    kind: AppNotificationKind.system,
    title: 'New offers near you',
    body: '3 new campaigns in Nasimi this week.',
    at: _d(-7, 10),
    read: true,
  ),
];
