# WeCollab

UGC marketplace for Baku venues: restaurants, cafés and hotels publish campaigns, local creators apply, visit and post content.

- **web/** – React 19 + Vite + TypeScript + Tailwind v4 (marketing website + business dashboard)
- **api/** – ASP.NET Core 9 Web API + EF Core + PostgreSQL, JWT auth

## Run locally

Prerequisites: Node 20+, .NET 9 SDK, Docker.

```powershell
docker compose up -d db                 # Postgres on localhost:5433

cd api
dotnet run --launch-profile http        # http://localhost:5274 — migrates + seeds on start

cd ../web
npm install
npm run dev                             # http://localhost:5173 (proxies /api to the API)
```

Demo business login: `demo@wecollab.az` / `Password123!`

In development, verification / reset codes are shown on screen and logged by the API (`LogEmailSender`).

## What's included

**Marketing site** — For Brands (home), For Creators, Pricing (monthly/yearly), Blog + Article (API-backed), Terms, Privacy, Download app, 404, newsletter signup (stored as leads).

**Auth & onboarding** — Login, Google sign-in (dev stub), signup fork, signup, 6-digit email verification, company details, "how did you find us", welcome, forgot password (email → code → new password).

**Dashboard**
- Campaigns — Active / Scheduled / Draft / Completed tabs, list + calendar (monthly/quarterly), full campaign editor (rich-text details, media upload, creator requirements, tiered Instagram/TikTok offers, deliverables, handles, scheduling, booking limits, approval mode, review, preview drawer), publish gated by an active plan, duplicate / close / delete.
- Bookings — Applications (master/detail with Overview, Metrics, Content, History), accept with creator's suggested slots + "other visits" conflict panel, propose new dates, decline with reasons + block; Upcoming calendar with "to confirm" queue; In progress with deliverables due, complete + rate, report, cancel; Completed table with rating/feedback; Archived (declined / expired / cancelled / no-show). Creator profile + invite to campaign.
- Reports — KPIs with period-over-period deltas, performance chart, engagement breakdown, top campaigns/content, CSV export.
- Content — filterable library with detail drawer (performance, download asset).
- Profile — about, social accounts, locations (map pin via OpenStreetMap, opening + excluded hours).
- Settings — account details & avatar, email/password/Google, preferences, delete account; notifications; plans & billing (subscribe, switch to yearly, card, billing details/VÖEN, invoice download, cancel/resubscribe flow).
- Help & support — FAQ, report an issue, contact.
- Setup checklist (sidebar + modal) and first-access welcome.

## Production notes

- **API (Render, Docker):** root `Dockerfile` builds `api/`. Set `DATABASE_URL` (`postgresql://user:pass@host:port/db`, e.g. the Supabase pooler) or `ConnectionStrings__Default`, plus `Jwt__Key` (≥32 chars). For persistent uploads set `Storage__SupabaseUrl` and `Storage__ServiceKey` (public bucket `uploads`). Health check: `/api/health`.
- **Web (Vercel):** root directory `web`, framework Vite. `web/vercel.json` proxies `/api` and `/uploads` to the Render API, so no CORS setup is needed.
- **Email:** no provider configured means no mail is delivered — codes only go to the log (`LogEmailSender`), and the API prints a warning at startup. `/api/health` reports which sender is live (`resend`, `smtp` or `log`). Configure one of:
  - Resend (simplest): `Email__ResendApiKey` = your `re_...` key, `Email__From` = `WeCollab <onboarding@resend.dev>` until your own domain is verified.
  - SMTP: `Email__Smtp__Host`, `Email__Smtp__Port` (587), `Email__Smtp__User`, `Email__Smtp__Password`, `Email__From`. For Gmail use an App Password, not the account password.
- Replace the mocked card capture in `BillingController` with a payment gateway.

## Social login (Google, Apple, Instagram)

The API runs the OAuth 2.0 authorization-code flow (`/api/auth/oauth/{provider}/start` → provider → `/api/auth/oauth/{provider}/callback`), validates Google/Apple ID tokens against their published keys, and links identities in the `UserLogins` table. Users can connect/disconnect providers in **Settings → Log in and security**. Instagram doesn't share an email, so new Instagram sign-ups are asked for one.

Configure credentials under `Auth` (env vars like `Auth__Google__ClientId`):

| Provider | Settings | Redirect URI to register |
|---|---|---|
| Google | `Auth:Google:ClientId`, `ClientSecret` | `{PublicBaseUrl}/api/auth/oauth/google/callback` |
| Apple | `Auth:Apple:ClientId` (Services ID), `TeamId`, `KeyId`, `PrivateKey` (.p8 contents) | `{PublicBaseUrl}/api/auth/oauth/apple/callback` (HTTPS required) |
| Instagram | `Auth:Instagram:ClientId`, `ClientSecret`, `ConfigId` (see below) | `{PublicBaseUrl}/api/auth/oauth/instagram/callback` |

Set `Auth:PublicBaseUrl` to the public site origin. In Development, providers without credentials use a built-in consent screen (`/auth/dev`) so the flows can be tested locally; disable with `Auth:DevStub=false`.

Instagram supports both Meta setups. With `ConfigId` (a Facebook Login for Business configuration id) it uses **Unified login**, and `ClientId`/`ClientSecret` are the main Meta app ID and secret from App settings → Basic. Without `ConfigId` it uses Instagram Login with the separate Instagram App ID and secret.

## Creator stats from Instagram

`POST /api/creators/{id}/instagram/refresh` reads the creator's public Business or Creator account through Meta's Business Discovery API and updates followers, average views and engagement rate (average likes + comments of up to 25 recent posts ÷ followers). Set `InstagramInsights:AccountId` (WeCollab's own Instagram professional account id) and `InstagramInsights:AccessToken` (with `instagram_basic`, `instagram_manage_insights` and `pages_read_engagement`).

## Landing page reels

Hero reels come from the `LandingReels` table (`GET /api/public/reels`). Each reel plays its `VideoUrl` (self-hosted, also used for hover previews); set `InstagramUrl` to a public reel permalink to play it through Instagram's embed player instead.
