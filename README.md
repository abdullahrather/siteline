# Siteline

Siteline is a job-site app for trade and field-service businesses. The office plans the work, the team does it on site, and the finished job becomes the invoice.

It's one Flutter codebase for Android, iOS, web, Windows, macOS and Linux, with a Laravel API behind it.

> Early development. What works today: signing in on every platform, planning jobs for customers and their sites, and each worker's own job list, in English and German.

## Features

- **Sign-in on every device.** Each device gets its own token, kept in the platform's secure storage (Keychain, Keystore, and so on). Signing out on one device leaves the others signed in.
- **Job planning.** A week of jobs, day by day. The office creates and edits jobs: customer, site, time, status and who does the work.
- **Customers and sites.** Search customers, page through them, and keep each customer's sites (a house, a shop, a building site).
- **Roles.** Owners and the office plan the work; workers see only the jobs they're assigned to. Each company sees only its own data.
- **Fits the screen.** A side rail on desktop, web and tablets; a bottom bar on phones.
- **Typed API client.** The server describes its API in OpenAPI (docs at http://localhost:8100/docs/api in development), and the app's Dart client is generated from it.
- **English and German**, following the device's language.
- **Light and dark themes**, following the device's setting.

## Stack

| Part | Technology |
|---|---|
| Apps | Flutter 3.50 (Dart), Riverpod, go_router, flutter_secure_storage, a client generated with OpenAPI Generator |
| Server | Laravel 13 (PHP 8.5), PostgreSQL 18, Sanctum tokens, Scramble (OpenAPI) |
| Quality | Pest, Larastan (max level), Pint, `flutter analyze`, `flutter test` |
| CI | GitHub Actions: server and app checks, plus a build for all six platforms on every change |

## Download

Each [release](https://github.com/abdullahrather/siteline/releases) has the app attached:

| Platform | File | Notes |
|---|---|---|
| Android | `siteline-android-….apk` | Install it directly ("install unknown apps" must be allowed). |
| Windows | `siteline-windows-…-x64.zip` | Unzip and run `siteline.exe`. |
| macOS | `siteline-macos-….zip` | Not signed with an Apple certificate, so open it with right-click → Open the first time. |
| Linux | `siteline-linux-…-x64.tar.gz` | Unpack and run `siteline`. |
| Web | `siteline-web-….zip` | Static files for any web server. |

iOS builds need Apple signing, so there's no iOS download yet; run it from source on a Mac.

The apps connect to `http://localhost:8100`, so they need the server from [Run it locally](#run-it-locally) on the same computer. Android doesn't allow plain HTTP in release builds, so the APK needs a server with HTTPS.

## Run it locally

You need Docker and the [Flutter SDK](https://docs.flutter.dev/get-started/install).

**Server** (answers on http://localhost:8100):

```bash
cp server/.env.example server/.env
docker compose run --rm server composer install
docker compose run --rm server php artisan key:generate
docker compose run --rm server php artisan migrate --seed
docker compose up
```

The seed adds a fictional electrical company with customers, sites and two weeks of jobs. Sign in with any of these (password `siteline-demo`):

| Email | Role |
|---|---|
| `owner@example.com` | Owner |
| `office@example.com` | Office |
| `worker@example.com` | Worker |
| `worker2@example.com` | Worker |

**App:**

```bash
cd app
flutter pub get
flutter run -d chrome                     # or: windows, macos, linux, an Android or iOS device
```

The app looks for the server at `http://localhost:8100`. On a phone, point it at your computer instead:

```bash
flutter run --dart-define=SITELINE_API=http://192.168.1.20:8100
```

Debug builds allow plain HTTP to a development server; release builds expect HTTPS.

## Tests

```bash
docker compose run --rm server sh -c "vendor/bin/pint --test && vendor/bin/phpstan analyse && vendor/bin/pest"
cd app && dart format --set-exit-if-changed lib test && flutter analyze && flutter test
```

## Changing the API

After changing the server's routes, requests or resources, regenerate the spec and the app's client (needs Docker):

```bash
scripts/generate-api.sh
```

CI fails if `server/openapi.json` or `app/packages/siteline_api` is out of date.

## Layout

| Folder | What |
|---|---|
| `server/` | The Laravel API |
| `app/` | The Flutter app for all platforms |
| `app/packages/siteline_api/` | The API client, generated from `server/openapi.json` |
| `scripts/` | `generate-api.sh` |
| `docker/` | The PHP development image and the test database setup |

## License

MIT
