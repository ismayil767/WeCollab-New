# WeCollab — creator app (Flutter)

The mobile side of WeCollab, for creators: browse campaigns Baku venues have
posted, apply with the times that suit you, track the visit, and deliver the
content you promised.

The business side lives in `web/` (React) and the API in `api/` (ASP.NET Core).
This app reuses that product's design tokens — the same purple `#5E3A8C`,
amber `#F7B844` and Inter Tight type you'll find in `web/src/index.css`.

## Run it

Flutter 3.50 or newer (Dart 3.14+).

```powershell
cd mobile
flutter pub get
flutter run
```

If the platform folders (`android/`, `ios/`, `web/`, `windows/`) are missing,
generate them once — `flutter create` fills in what isn't there and leaves
`lib/`, `pubspec.yaml` and `assets/` alone:

```powershell
flutter create --project-name wecollab_creator --org az.wecollab --platforms=android,ios,web,windows .
```

Then pick a device:

```powershell
flutter devices
flutter run -d chrome
```

### Backend

The app ships with an **on-device mock backend** and runs with nothing else
started — no API, no database. That's the default.

To point it at the real API instead:

```powershell
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=http://localhost:5274
```

Be warned: **the WeCollab API has no creator-facing endpoints yet.** It serves
the business dashboard only — `Creator` exists there as a read model for
businesses, not as an account that can log in. `ApiCreatorRepository`
(`lib/data/api_repository.dart`) names every route the app expects and throws
`UnimplementedError` for the ones that don't exist, so turning the flag off
fails loudly instead of silently returning nothing. The routes to build:

| Route | Purpose |
|---|---|
| `POST /api/auth/creator/signup` · `/login` | Creator accounts and JWT |
| `GET /api/creator/me` · `PUT` | Profile, socials, categories |
| `GET /api/creator/campaigns` | Open campaigns, filtered |
| `GET /api/creator/campaigns/{id}` | One campaign with venue + deliverables |
| `POST /api/creator/campaigns/{id}/apply` | Apply with suggested slots |
| `GET /api/creator/bookings` | The creator's own bookings |
| `POST /api/creator/bookings/{id}/accept-slot` | Take a venue's proposed time |
| `POST /api/creator/bookings/{id}/withdraw` | Withdraw or cancel |
| `POST /api/creator/bookings/{id}/content` | Submit a deliverable |
| `POST /api/creator/bookings/{id}/rating` | Rate the venue |
| `GET /api/creator/content` | Delivered content with metrics |
| `GET /api/creator/notifications` | Invites, proposals, deadlines |

On an Android emulator the host machine is `10.0.2.2`, which
`defaultApiBaseUrl()` already handles.

## Tests

```powershell
flutter test
```

## Layout

```
lib/
  config.dart            Mock-vs-API switch
  theme/                 Colours, type ramp, ThemeData — ported from web/src/index.css
  models/                Campaign, Booking, Creator, ContentItem — mirrors api/Domain/Entities.cs
  data/
    creator_repository.dart   The interface every screen talks to
    mock_repository.dart      In-memory backend (default)
    mock_data.dart            Seeded venues, campaigns, bookings
    api_client.dart           HTTP + JWT
    api_repository.dart       The real backend, once it exists
  state/app_state.dart   One ChangeNotifier for the whole app
  widgets/               Buttons, badges, cards, inputs — the shared kit
  screens/
    auth/                Welcome, log in, sign up
    shell.dart           Bottom navigation
    discover/            Feed, filters, campaign detail, apply flow
    bookings/            Collabs by stage, booking detail, submit content
    content/             Delivered content and its performance
    profile/             Profile, track record, socials, edit
    notifications_screen.dart
```

## What the screens do

**Discover** — a feed of open campaigns, newest matches first. Search, category
chips, and a filter sheet for offer type, category, district and "only offers I
qualify for". A campaign you've already applied to drops out of the feed.

**Campaign detail** — gallery, what you get, what you deliver, the venue's
requirements, and who the venue is. If your follower count is under the
campaign's minimum you're told plainly, but you can still apply.

**Apply** — two steps: choose up to three visit slots and party size, then add
a note and send. Applications expire after six days, as on the business side.

**Collabs** — four stages, mirroring `BookingStatus` in the API: Applied,
Upcoming, To deliver, Done. A booking where the venue proposed different times,
or invited you, is flagged and answerable in one tap.

**Booking detail** — status, the proposal or invite if there is one,
deliverable progress, the full timeline of events, and rating the venue once
it's done.

**Content** — totals across everything you've delivered, what's still due, and
a grid of delivered pieces with per-post metrics.

**Profile** — your stats, track record (completed collabs, rating, no-shows),
connected accounts, and an edit screen.

## Known gaps

- Photo and video picking is a row of sample images. Swap `_samples` in
  `lib/screens/bookings/submit_content_sheet.dart` for `image_picker`.
- Social OAuth, password reset and push notifications all need the API.
- Calendar export from an upcoming visit isn't wired up.
- Screens follow WeCollab's existing design system rather than the Figma
  creator-app frames, which weren't readable without a signed-in session.
