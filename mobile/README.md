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

It starts on an in-memory backend, so nothing else has to be running. To point
it at the real API instead:

```powershell
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=http://localhost:5274
```

On an Android emulator the host is reached at `10.0.2.2`, which is the default
when no `API_BASE_URL` is given.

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

## The API it expects

`USE_MOCK=false` points `ApiCreatorRepository` at these routes. **None of them
exist yet** — the API in `api/` is entirely business-facing, with no creator
auth. Each unbuilt route throws `UnimplementedError` rather than failing
quietly.

| Method | Route |
|---|---|
| POST | `/api/creator/auth/login` |
| POST | `/api/creator/auth/register` |
| GET | `/api/creator/me` |
| PUT | `/api/creator/me` |
| GET | `/api/creator/campaigns` |
| GET | `/api/creator/campaigns/{id}` |
| GET | `/api/creator/bookings` |
| POST | `/api/creator/bookings` |
| POST | `/api/creator/bookings/{id}/accept-slot` |
| POST | `/api/creator/bookings/{id}/withdraw` |
| POST | `/api/creator/bookings/{id}/content` |
| POST | `/api/creator/bookings/{id}/rating` |
| GET | `/api/creator/notifications` |

## Known gaps

Screens in the Figma file that are not built yet: the multi-step Onboarding
(Verify, Connect accounts, About, Interests, Notifications, Queue, Approved,
Refused), Forgot password, Venue profile, Saved campaigns, Portfolio, Invite a
friend, and the Settings tree.

Images are the web app's photos copied into `assets/img/`; where one is
missing a card falls back to a pastel tile, which is also how the comps show
placeholder media.
