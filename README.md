# <img src="app/assets/icon/siteline.svg" width="40" alt=""> Siteline

[![CI](https://github.com/abdullahrather/siteline/actions/workflows/ci.yml/badge.svg)](https://github.com/abdullahrather/siteline/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/abdullahrather/siteline)](https://github.com/abdullahrather/siteline/releases)
[![Documentation](https://img.shields.io/badge/docs-guides-C2410C)](https://siteline.abdullahrather.com)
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

**[Documentation](https://siteline.abdullahrather.com)** · [What it does](docs/features.md) · [Download](docs/download.md) · [Run it locally](#run-it-locally)

**[Watch the video](https://siteline.abdullahrather.com/#video)** (two minutes): a quote becomes a job, the job is done without a signal, and the invoice follows.

| | |
|---|---|
| ![The office's week of jobs, with one job open beside the list](docs/screenshots/1-office.webp) | ![A finished job on a worker's phone: work done, checklist, time, materials and the customer's signature](docs/screenshots/2-on-site.webp) |
| The office plans the week; a job opens beside the list. | On site: work done, checklist, time, materials and the customer's signature. |
| ![Dictation: listening, then the notes and materials to check](docs/screenshots/3-dictation.webp) | ![The day's jobs on a map, numbered in the order they start](docs/screenshots/4-map.webp) |
| Dictation: say what was done, then check the notes and materials. | The day's jobs on a map, in the order they start. |
| ![An issued, paid invoice with its lines and VAT](docs/screenshots/5-invoice.webp) | ![A sent quote waiting for the customer's answer](docs/screenshots/6-quote.webp) |
| An issued invoice: PDF with ZUGFeRD inside, or XRechnung and Peppol XML. | A sent quote; once accepted, it becomes a planned job. |

The people, companies and addresses in the demo data are made up.

## What it does

- **Plans the week:** jobs with customer, site, time and team, on a week view and on a map of the day.
- **Works without a signal:** checklists, time, materials, photos and the customer's signature are kept on the phone and sent when the connection is back.
- **Writes the notes:** a worker says what they did, and a local speech and language model sorts it into notes and materials to check.
- **Quotes and invoices:** an accepted quote becomes a job, and a finished job becomes an invoice, with down payments, credit notes, reverse charge and the small business rule.
- **E-invoices:** ZUGFeRD, XRechnung and Peppol, each checked with the reference validators in CI.
- **Keeps everyone up to date:** live updates in the office, and notifications on the phone.
- **In English and German,** in light and dark colours, and accessible on every screen.

[All of it in detail](docs/features.md)

## Run it locally

You need Docker and the [Flutter SDK](https://docs.flutter.dev/get-started/install). No paid service is needed.

```bash
cp server/.env.example server/.env
docker compose run --rm server composer install
docker compose run --rm server php artisan key:generate
docker compose run --rm server php artisan migrate --seed
docker compose up

cd app && flutter pub get && flutter run -d chrome   # in a second terminal
```

Sign in as `office@example.com` or `worker@example.com` with the password `siteline-demo`.

- [More about running it](docs/run-locally.md): all accounts, the app on a phone, live updates and maps
- [Dictation](docs/dictation.md) and [push notifications](docs/push-notifications.md), both optional
- [Backups, monitoring and security](docs/operations.md)
- [How offline and sync work](docs/offline.md)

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

## Layout

| Folder | What |
|---|---|
| `server/` | The Laravel API |
| `app/` | The Flutter app for all platforms |
| `app/packages/siteline_api/` | The API client, generated from `server/openapi.json` |
| `scripts/` | `generate-api.sh`, `validate-einvoices.sh` |
| `docker/` | The PHP development image and the test database setup |
| `docs/screenshots/` | The screenshots above, from the demo data |
| `site/` | The [documentation](https://siteline.abdullahrather.com), made from the Markdown files in `docs/` |

[Development](docs/development.md) has the tests, how to change the API, signing and releases.

## Contributing

Bug reports, ideas and pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Report security problems privately, as [SECURITY.md](SECURITY.md) describes.

## License

[MIT](LICENSE)
