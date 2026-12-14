# <img src="app/assets/icon/siteline.svg" width="40" alt=""> Siteline

[![CI](https://github.com/abdullahrather/siteline/actions/workflows/ci.yml/badge.svg)](https://github.com/abdullahrather/siteline/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/abdullahrather/siteline)](https://github.com/abdullahrather/siteline/releases)
[![License: MIT](https://img.shields.io/github/license/abdullahrather/siteline)](./LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/abdullahrather/siteline)](https://github.com/abdullahrather/siteline/commits/main)

![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Laravel 13](https://img.shields.io/badge/Laravel-13-FF2D20?logo=laravel&logoColor=white)
![PHP 8.5](https://img.shields.io/badge/PHP-8.5-777BB4?logo=php&logoColor=white)
![PostgreSQL 18](https://img.shields.io/badge/PostgreSQL-18-4169E1?logo=postgresql&logoColor=white)
![Platforms: Android, iOS, Web, Windows, macOS, Linux](https://img.shields.io/badge/Platforms-Android_%7C_iOS_%7C_Web_%7C_Windows_%7C_macOS_%7C_Linux-555555)

Siteline is a job-site app for trade and field-service businesses. The office plans the work, the team does it on site, and the finished job becomes the invoice.

It's one Flutter codebase for Android, iOS, web, Windows, macOS and Linux, with a Laravel API behind it.

It does all it set out to do: planning, offline work on site, quotes, invoices and e-invoices, live updates, dictation, backups and monitoring, in English and German. The people, companies and addresses in the demo data are made up.

## Screenshots

| | |
|---|---|
| ![The office's week of jobs, with one job open beside the list](docs/screenshots/1-office.webp) | ![A finished job on a worker's phone: work done, checklist, time, materials and the customer's signature](docs/screenshots/2-on-site.webp) |
| The office plans the week; a job opens beside the list. | On site: work done, checklist, time, materials and the customer's signature. |
| ![Dictation: listening, then the notes and materials to check](docs/screenshots/3-dictation.webp) | ![The day's jobs on a map, numbered in the order they start](docs/screenshots/4-map.webp) |
| Dictation: say what was done, then check the notes and materials. | The day's jobs on a map, in the order they start. |
| ![An issued, paid invoice with its lines and VAT](docs/screenshots/5-invoice.webp) | ![A sent quote waiting for the customer's answer](docs/screenshots/6-quote.webp) |
| An issued invoice: PDF with ZUGFeRD inside, or XRechnung and Peppol XML. | A sent quote; once accepted, it becomes a planned job. |

## Features

- **Sign-in on every device.** Each device gets its own token, kept in the platform's secure storage (Keychain, Keystore, and so on). Signing out on one device leaves the others signed in.
- **Job planning.** A week of jobs, day by day. The office creates and edits jobs: customer, site, time, status and who does the work.
- **Checklists.** The office lists what to do on a job; workers tick it off on site.
- **Time tracking.** Workers start and stop a timer on a job. Everyone's time and the total show on the job.
- **Materials.** Workers record what they used on a job (cable, sockets and so on), with the quantity and unit. Prices come later, on the invoice.
- **Photos.** Workers take photos on a job, or pick them from the device. They're kept on the device until uploaded.
- **Customer's signature.** The customer writes their name and signs on the screen when the work is done.
- **Map of the day.** The day's jobs as numbered pins on an OpenStreetMap map, in the order they start, with the list below. Sites are found on the map from their address.
- **Work done.** The team writes what they did on each job, offline too, and the office can correct it. It goes into the job report under its own heading. When the same text changes on two devices, the later change wins.
- **Dictation.** A worker says what they did, what they used or installed and what's still open; the server writes down the words with Whisper and sorts them with a local language model into work notes and material lines. The worker checks both, unticks what's wrong, and adds the rest to the job. Everything runs on your own machine. Off until you set it up; see [Dictation](#dictation).
- **Job report.** A PDF of the job for the customer: the details, the checklist, the time, the materials, the photos and the signature, in the app's language. Share it from a phone, download it on the web, or save it on a desktop.
- **Quotes.** The office writes a quote for a customer's site: lines with quantities, units, prices and VAT rates, and an optional date it's valid until. A draft can be changed or deleted; marking it sent gives it the next quote number of the year and today's date, and fixes it. When the customer accepts, the quote becomes a planned job at that site, ready to schedule; until it gets a date, the office sees it above every week of jobs. A declined quote stays on record and can be reopened if the customer changes their mind. A sent quote past its valid-until date shows as expired, and accepting it asks first. The PDF comes in the app's language.
- **Invoices.** The office starts an invoice from a job. A job that came from a quote starts with the quote's lines and currency; any other job starts with a line for the time worked at the company's hourly rate and a line for each material. A draft can be changed freely (lines, prices, VAT rates, discounts, currency). Issuing it gives it the next number of the year (2026-0001, 2026-0002 and so on, without gaps), today's date and a due date from the payment term, and keeps the company's and customer's details as they were. After that it can't be changed or deleted, only marked paid or unpaid; unpaid ones past their due date show as overdue. A mistake on an issued or paid invoice is put right by cancelling it: that makes a credit note (Stornorechnung) with the next number, today's date and the same lines, which names the invoice it cancels and shows its amounts negative. The job can then get a new invoice. For long jobs, the office can send down payment invoices (Abschlagsrechnungen) first, as many as needed; the job's final invoice (Schlussrechnung) then lists each one it deducts with its net and VAT, and asks only for what's still to pay. A down payment that a final invoice deducts can't be cancelled. An invoice can also be reverse charge (§ 13b UStG, common for building work for other building firms: the customer owes the VAT, so the invoice has none, names both VAT IDs and says why), and a company can be a small business (§ 19 UStG), whose invoices start without VAT and say so. Each invoice carries the service date (Leistungsdatum), the day or period of the work: it starts from the job's time entries, or else its planned dates, and can be changed on the draft. Totals are worked out per VAT rate, to the cent, and the PDF comes in the app's language. Issuing needs the service date, and the company's address, VAT ID or tax number, email, phone and IBAN, so every issued invoice can also be an e-invoice.
- **Live updates.** The office's screens show changes as they happen, without reloading, and a worker's device fetches a job as soon as it's assigned or changed. Runs on Laravel Reverb, a WebSocket server that comes with the server.
- **Notifications.** A bell with the number of unread notifications. Workers hear when they're put on or taken off a job and when a job of theirs is cancelled; the office hears when a job is finished. Tap one to open the job.
- **Push notifications** on Android and the web, through Firebase Cloud Messaging, so they arrive when the app is closed. Each device gets them in its own language. Off until you add your own Firebase project; see [Push notifications](#push-notifications).
- **Customers and sites.** Search customers, page through them, and keep each customer's billing address and sites (a house, a shop, a building site).
- **E-invoices.** An issued invoice downloads as XRechnung 3.0 (UN/CEFACT CII), the German standard, or as Peppol BIS Billing 3.0 (UBL), used across Europe. The PDF of an issued invoice is itself a ZUGFeRD e-invoice: a PDF/A-3 with the EN 16931 XML inside, which people read as a normal PDF and accounting software reads as data. Customers can carry a VAT ID, a buyer reference such as a Leitweg-ID for public bodies, and a Peppol ID; Peppol needs the Peppol IDs of the company and the customer. Reverse charge and small business invoices use the VAT categories AE and E with their exemption reason. Down payment invoices go out as type 326, and final invoices carry the prepaid amount and refer to the down payments they deduct. Credit notes go out as type 381 with a reference to the cancelled invoice, and as UBL CreditNote for Peppol. Discounts become negative quantities and 0 % lines are zero-rated, as EN 16931 expects. CI checks every format: XRechnung and Peppol with KoSIT's validator, the reference tool for German e-invoices, and the ZUGFeRD PDF with Mustang, which checks the PDF/A-3 with veraPDF and the XML against EN 16931.
- **Company details.** The owner keeps the company's address, VAT ID, tax number, bank account, hourly rate, VAT rate and payment term, for quotes and invoices. The office can see them; workers can't.
- **Works offline.** Workers' jobs from a week ago to a month ahead are kept on the device, so they open without a connection, also after restarting the app. Starting and finishing a job, ticking off the checklist, recording time and materials, taking photos and getting the signature work offline too; each change waits in an outbox and is sent when the connection is back. See [Offline and sync](#offline-and-sync).
- **Roles.** Owners and the office plan the work; workers see only the jobs they're assigned to. Each company sees only its own data.
- **Fits the screen.** A side rail on desktop, web and tablets; a bottom bar on phones. On large screens, jobs, customers, quotes and invoices open beside their list.
- **Keyboard.** Ctrl+S (⌘S on a Mac) saves any form, as the Save button does.
- **Accessible.** Every screen meets Flutter's accessibility guidelines in light and dark: tap targets of at least 48 px, a label on everything tappable for screen readers, and readable text contrast. Screens also fit in German and with text enlarged to 200 %. Tests check all of this on each screen, scrolled from top to bottom.
- **Backups and monitoring.** A nightly encrypted backup of the database, photos and signatures, kept for two weeks, with a one-line restore. A health check every five minutes, a `/up` endpoint for uptime monitors, and an email when something is wrong. See [Backups and monitoring](#backups-and-monitoring).
- **Typed API client.** The server describes its API in OpenAPI (docs at http://localhost:8100/docs/api in development), and the app's Dart client is generated from it.
- **English and German**, following the device's language.
- **Light and dark themes**, following the device's setting.

## Stack

| Part | Technology |
|---|---|
| Apps | Flutter 3.50 (Dart), Riverpod, go_router, Drift (SQLite) for offline data, flutter_secure_storage, a client generated with OpenAPI Generator |
| Server | Laravel 13 (PHP 8.5), PostgreSQL 18, Sanctum tokens, Reverb for live updates, Firebase Cloud Messaging for push, Scramble (OpenAPI), dompdf for PDFs, horstoeko/zugferd for XRechnung and ZUGFeRD |
| Dictation | record (microphone), speaches (Whisper) and Ollama, both local |
| Maps | flutter_map with OpenStreetMap tiles, Nominatim for addresses |
| Operations | pg_dump backups in encrypted ZIPs, Laravel's scheduler, a `/up` health endpoint, email alerts |
| Quality | Pest, Larastan (max level), Pint, `flutter analyze`, `flutter test`, KoSIT validator and Mustang for e-invoices |
| CI | GitHub Actions: server and app checks, and a build for all six platforms alongside them; changes to only the server or the docs skip the builds |

## Download

Each [release](https://github.com/abdullahrather/siteline/releases) has the app attached:

| Platform | File | Notes |
|---|---|---|
| Android | `siteline-android-….apk` | Install it directly ("install unknown apps" must be allowed). Every release is signed with the same key, so a new version installs over the old one. |
| Windows | `siteline-windows-…-x64.msix` | Installer. Windows trusts it once you add the app's certificate: open `siteline-windows-certificate.cer`, choose Install Certificate → Local Machine → Place all certificates in "Trusted People". Then open the `.msix`. |
| Windows | `siteline-windows-…-x64.zip` | No install: unzip and run `siteline.exe`. |
| macOS | `siteline-macos-….dmg` | Open it and drag Siteline into Applications. It isn't signed with an Apple certificate, so macOS blocks it the first time; allow it under System Settings → Privacy & Security → Open Anyway. |
| Linux | `siteline-linux-…-x86_64.AppImage` | Make it executable (`chmod +x`) and run it. Needs GTK 3 and libsecret, which most desktops have. |
| Linux | `siteline-linux-…-x64.tar.gz` | Unpack and run `siteline`. |
| Web | `siteline-web-….zip` | Static files for any web server. Served over HTTPS, it installs as an app: on an iPhone, open it in Safari and choose Share → Add to Home Screen; in Chrome or Edge, choose Install. Once opened, it opens again without a connection. |

iOS builds need Apple signing, so there's no iOS download yet; run it from source on a Mac.

The apps connect to `http://localhost:8100`, so they need the server from [Run it locally](#run-it-locally) on the same computer. Android doesn't allow plain HTTP in release builds, so the APK needs a server with HTTPS.

## Run it locally

You need Docker and the [Flutter SDK](https://docs.flutter.dev/get-started/install).

**Server** (answers on http://localhost:8100, with live updates on port 8180):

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

**Live updates:** `docker compose up` also starts Reverb on port 8180, on the same host as the API. The app asks the API where to connect (`GET /api/live`) and signs its private channels at `/api/broadcasting/auth`. If the connection drops, it connects again after a pause and catches up. Workers' devices also sync every 30 seconds, so nothing is lost while Reverb is down. The `REVERB_APP_*` values in `.env.example` are for local use; a real installation sets its own random ones.

**Maps:** the app loads map tiles from `tile.openstreetmap.org`, and the server looks up new or changed site addresses with the public Nominatim server, both free under the [OpenStreetMap tile](https://operations.osmfoundation.org/policies/tiles/) and [Nominatim usage policies](https://operations.osmfoundation.org/policies/nominatim/) for light use. A busy installation runs its own Nominatim and sets `GEOCODER_URL` in `server/.env`. A site whose address isn't found stays off the map and shows "Not on the map" in the list. The seed data has its coordinates already.

## Push notifications

Push goes through Firebase Cloud Messaging, which is free. It's off until you connect your own Firebase project. Without one, the app still shows notifications in its bell.

1. In the [Firebase console](https://console.firebase.google.com), create a project. Add an Android app with the package name `com.abdullahrather.siteline`, and a web app.
2. Under **Project settings → Cloud Messaging → Web Push certificates**, generate a key pair. Copy the public key.
3. Under **Project settings → Service accounts**, generate a private key. Save it as `server/storage/app/private/firebase.json`, which is never committed. In `server/.env`, set `FCM_CREDENTIALS=/app/storage/app/private/firebase.json` (the path inside the container).
4. Put the app's Firebase settings in `app/firebase.json`, which is never committed either. The values come from the two apps' settings in the console:

   ```json
   {
     "FIREBASE_API_KEY": "…",
     "FIREBASE_PROJECT_ID": "…",
     "FIREBASE_SENDER_ID": "…",
     "FIREBASE_ANDROID_APP_ID": "1:…:android:…",
     "FIREBASE_WEB_APP_ID": "1:…:web:…",
     "FIREBASE_VAPID_KEY": "…"
   }
   ```

5. Run or build the app with them: `flutter run --dart-define-from-file=firebase.json`.

On the notifications screen, people turn push on for their device. Android 12 and older allow it without asking. Signing out stops push on that device. Browsers need the web app served over HTTPS, or from `localhost`, and at the root of its domain, where `web/firebase-messaging-sw.js` shows the notifications. iOS push isn't set up, because it needs Apple's paid developer account.

## Backups and monitoring

`docker compose up` also starts a scheduler, which backs up every night at 02:00 and checks the server every five minutes.

**Backups.** Each backup is one ZIP in `server/storage/app/backups`: the database (`pg_dump`) and every stored photo and signature, encrypted with AES-256 under the app key. The latest 14 are kept. Copy them somewhere else as well, such as another disk or another machine, and keep a copy of `APP_KEY`: a backup can only be restored by a server with the same key.

```bash
docker compose run --rm server php artisan siteline:backup                    # one now
docker compose run --rm server php artisan siteline:restore storage/app/backups/siteline-2026-12-14-020000.zip
```

A restore replaces every company, job, photo and signature with what's in the backup, after asking. It's all or nothing: if the database part fails, nothing changes.

**Monitoring.**
- `GET /up` answers 200 while the database and file storage work, and 500 when they don't. Point an uptime monitor at it, such as Uptime Kuma, which runs locally.
- `siteline:check-health` warns when the latest backup is more than 26 hours old or Reverb can't be reached.
- Errors the server hits are reported too.
- Each problem is logged. Set `OPERATIONS_EMAIL` in `server/.env` to also get an email, at most one an hour for each kind of problem, through the mail settings in the same file.

## Security

What the server does:
- **Sign-in:** each device gets its own token. Five sign-in attempts a minute are allowed for each email address from each network address. A device that hasn't been used for 90 days is signed out by a nightly job.
- **Access:** every request is checked against the person's company and role. Workers only reach the jobs they're assigned to, and only change the time and materials they recorded themselves.
- **Rate limits:** 300 requests a minute per person, which covers a phone sending a day's offline changes at once. Dictation is limited to 6 a minute.
- **Uploads:** photos must be JPEG, PNG or WebP up to 10 MB, signatures PNG up to 2 MB, and dictations WAV up to 25 MB. The file's content is checked, not just its name.
- **Responses:** they tell browsers not to guess file types, not to show the API in frames, and not to pass on its addresses. Over HTTPS, they also tell browsers to stay on HTTPS.
- **Documents:** PDFs are made without loading anything from the network.

For a real installation, in `server/.env`:
- Set `APP_ENV=production` and `APP_DEBUG=false`, so errors don't show details.
- Generate a fresh `APP_KEY` and keep a copy with the backups.
- Set your own random `REVERB_APP_KEY` and `REVERB_APP_SECRET`.
- Serve the API and Reverb over HTTPS, behind a reverse proxy such as Caddy.

## Dictation

Dictation needs two local servers. Without them the app doesn't offer it.

1. **Whisper**, for the words: [speaches](https://speaches.ai), an OpenAI-compatible speech server.

   ```bash
   docker run -d --name speaches -p 8001:8000 ghcr.io/speaches-ai/speaches:latest-cpu
   curl -X POST http://localhost:8001/v1/models/Systran/faster-whisper-small
   ```

   With an NVIDIA GPU, use the `latest-cuda` image with `--gpus all`.
2. **Ollama**, to sort the words into notes and materials: install it from [ollama.com](https://ollama.com), then `ollama pull qwen3.5:9b`.
3. In `server/.env`, point the server at both. From the server container, the host is `host.docker.internal`:

   ```
   DICTATION_WHISPER_URL=http://host.docker.internal:8001
   DICTATION_OLLAMA_URL=http://host.docker.internal:11434
   ```

   `DICTATION_WHISPER_MODEL` and `DICTATION_OLLAMA_MODEL` choose other models.

Then restart the server. Workers get a **Dictate** button under **Work done**. The app records 16 kHz mono and sends it with the app's language (English or German); nothing is saved until the worker adds it to the job. On a laptop with speaches on the CPU and Ollama on the GPU, a 15-second recording took about 8 seconds once the model was loaded, and about 20 the first time. Browsers allow the microphone only over HTTPS or from `localhost`.

## Tests

```bash
docker compose run --rm server sh -c "vendor/bin/pint --test && vendor/bin/phpstan analyse --memory-limit=1G && vendor/bin/pest"
cd app && dart format --set-exit-if-changed $(find lib test -name '*.dart' ! -name '*.g.dart') && flutter analyze && flutter test
```

To check the e-invoices, let the tests write them, then validate them. The script downloads KoSIT's validator with the XRechnung and Peppol configurations, and Mustang for the ZUGFeRD PDF, once, and uses Java, or a Java container when Java isn't installed:

```bash
docker compose run --rm -e EINVOICE_SAMPLES=/app/storage/framework/testing/einvoices server vendor/bin/pest tests/Feature/EInvoiceTest.php
scripts/validate-einvoices.sh server/storage/framework/testing/einvoices
```

**Performance budgets**, checked in CI:

- **Download size:** each platform's package has a budget, about 10 % above its size when the budget was set: Android 75 MB, macOS 31 MB, Windows 22 MB, Linux and web 17 MB each. A bigger package fails the build. The budgets are in `.github/workflows/build.yml`.
- **Database queries:** every list (jobs, sync, customers, quotes, invoices, team, notifications) runs as many queries for 10 rows as for 2 (`tests/Feature/QueryBudgetTest.php`). Outside production, lazy loading a relation is an error, so a missed eager load fails the tests.

## Offline and sync

Workers' apps keep their jobs in a local SQLite database (Drift; on the web, SQLite in WebAssembly). Office screens work online.

- **Sync:** every 30 seconds, when the app opens and on pull-to-refresh, the app first sends its outbox, oldest change first, then asks `GET /api/sync?since=<cursor>` for the jobs changed since the last sync. The answer also lists every job the device should keep, so jobs that were deleted, reassigned or are now outside the window disappear.
- **Conflicts:** a status change or a tick carries the time it was made. The later change wins, whether it was made on a device or in the office. A device clock that runs ahead counts as the server's current time.
- **Time entries, materials and photos** get their ID on the device, so sending one again saves the same one, and deleting one that's already gone is fine. People change only their own time, materials and photos.
- **Uploads:** photos and signatures wait in the outbox, with their image, and are uploaded while the app is open, oldest first. A photo deleted before it was uploaded never leaves the device. Uploaded images are fetched from the server when shown, so they need a connection. The server keeps them on its local disk (`storage/app/private/jobs/<job id>`) and serves them only to people who can see the job.
- **Rejected changes:** a change for a job that was deleted or given to someone else is dropped, and the app says so.
- **Signing out** removes the jobs and any changes not sent yet from the device; the app asks first if there are any.

On the web, Drift needs `app/web/sqlite3.wasm` (from sqlite3.dart 3.9.3) and `app/web/drift_worker.js` (from drift 2.36.0). Replace both when those packages are upgraded. The web app's own files are kept by `app/web/app_worker.js`, which takes each from the network when it can and from its saved copy when it can't, so the web app opens offline too.

## App icon

The icon's source is `app/assets/icon/siteline.svg`. The PNGs next to it are what each platform starts from: `icon.png` (square), `foreground.png` (Android's adaptive icon, on the brand orange) and `macos.png` (with the margin macOS icons have). After changing them, `dart run flutter_launcher_icons` in `app/` makes every platform's icon.

## Signing

Releases sign the Android app and the Windows installer with the app's own keys, kept as GitHub secrets (`ANDROID_KEYSTORE`, `WINDOWS_CERTIFICATE` and `SIGNING_PASSWORD`). `scripts/create-signing-keys.sh` makes them once and sets the secrets; it needs a JDK's `keytool`, `openssl` and a signed-in `gh`. Back up the folder it writes: Android accepts an update only from the same key. A release fails if the secrets are missing; pull requests without them, such as Dependabot's, build with Android's debug key and an unsigned MSIX. Local builds use the debug key.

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
| `scripts/` | `generate-api.sh`, `validate-einvoices.sh` |
| `docker/` | The PHP development image and the test database setup |
| `docs/screenshots/` | The screenshots above, from the demo data |

## Releases

Every pull request merged into `main` is released automatically: the version goes up by a patch, or by a minor or major version with the `release:minor` or `release:major` label, and `skip-release` releases nothing. The release then builds the app for every platform from the merged code and attaches the files (see [Download](#download)), signed as described in [Signing](#signing).

## Contributing

Bug reports, ideas and pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Report security problems privately, as [SECURITY.md](SECURITY.md) describes.

## License

MIT
