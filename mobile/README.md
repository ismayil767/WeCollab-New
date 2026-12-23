# WeCollab — creator app

The creator side of WeCollab as a Flutter app: find campaigns from Baku
venues, apply with two times, track the visit, deliver the content.

The UI follows the **CREATORS APP** frames in the team's Figma file
(`ADtSEoaMgD5MJUeEQnlgW5`) — Feed, Campaign, Apply, Collabs, Inbox and
Profile.

## Run it

```powershell
flutter pub get
flutter run
```

It talks to the real API by default (see below). To try it without any server,
use the in-memory backend:

```powershell
flutter run --dart-define=USE_MOCK=true
```

On an Android emulator the host is reached at `10.0.2.2:5274`, which is the
default when no `API_BASE_URL` is given. On the emulator add
`--no-enable-impeller`, because Impeller's OpenGLES path renders a black
screen on it:

```powershell
flutter run -d emulator-5554 --no-enable-impeller
```

Demo login (seeded by the API): `aysel@mail.com` / `wecollab`.

## Design notes

Tokens are read straight off the Figma frames and live in `lib/theme/`:

| | |
|---|---|
| Ink | `#2A1A3E` |
| Body | `#615673` |
| Purple | `#5E3A8C` |
| Amber | `#F7B844` |
| Page tint | `#F5F3F8` |
| Lavender surface | `#F3EFF9` |
| Hairline | `#ECE8F2` |

Layout is a 402pt artboard with 16pt gutters; cards are 370 wide at `r16`
with 20pt of padding, buttons `r12`, chips and the nav bar fully rounded.

**Typeface.** The design is set in **BDO Grotesk**, which is commercially
licensed and can't be bundled. Inter Tight stands in — a close grotesque, and
the face the WeCollab web app uses. To switch, drop the files into
`assets/fonts/`, add the family to `pubspec.yaml`, and change `kFontFamily` in
`lib/theme/typography.dart`.

The design uses only weights 400 and 500, and large headings are **400**, so
screen titles read light rather than bold. That is deliberate, not a bug.

## Layout

```
lib/
  theme/          colours, type ramp, spacing, ThemeData
  models/         creator, venue, campaign, booking, content, review, inbox
  data/           repository interface, mock backend, HTTP client
  state/          one AppState (ChangeNotifier)
  util/           formatting
  widgets/        buttons, pills, cards, floating nav
  screens/
    auth/         welcome, log in, sign up
    feed/         feed, campaign card, campaign detail, filters, results
    apply/        the three-step apply flow and its success screen
    collabs/      the five tabs, booking detail, submit content
    inbox/        grouped notifications
    profile/      profile and edit
```

## The API

Start Postgres and the API as the root README describes
(`dotnet run --launch-profile http` in `api/`; it migrates and seeds itself).
`ApiCreatorRepository` uses these routes, all under `/api/creator` and
creator-only:

| Method | Route |
|---|---|
| POST | `auth/login`, `auth/register` |
| POST | `auth/verify`, `auth/resend` (email code) |
| GET / PUT / DELETE | `me` |
| POST | `me/submit` (send the profile for review) |
| GET | `campaigns`, `campaigns/{id}` |
| GET / POST | `bookings` |
| POST | `bookings/{id}/accept-slot`, `/withdraw`, `/content`, `/rating`, `/report` |
| GET | `content`, `notifications` |
| GET | `venues/{id}`, `blocked-venues` |
| POST / DELETE | `venues/{id}/block` |
| POST | `venues/{id}/report`, `support` |

Forgot password uses the shared `/api/auth/forgot`, `/forgot/verify` and
`/reset` routes, and Settings > Set password uses `/api/settings/password`.
In Development the API returns the 6-digit codes in the response, because no
mail provider is configured, and the app shows them on screen.

## Known gaps

- The Figma frames for Venue profile, Profile sub-pages, Settings, Apply,
  Filters and Campaign could not be fetched (Figma's API rate limit), so those
  screens follow the app's own conventions rather than the comps. Compare them
  once the limit resets.
- Calendar and Directions copy the details to the clipboard (no plugin yet).
- The session token is kept in memory, so the app asks you to sign in again
  after a restart.
- Notification switches in Settings are kept on the device only.

Images are the web app's photos copied into `assets/img/`; where one is
missing a card falls back to a pastel tile, which is also how the comps show
placeholder media.
