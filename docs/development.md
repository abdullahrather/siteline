# Development

How to change Siteline and check the change. [Run it locally](run-locally.md) first.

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

## Changing the API

After changing the server's routes, requests or resources, regenerate the spec and the app's client (needs Docker):

```bash
scripts/generate-api.sh
```

CI fails if `server/openapi.json` or `app/packages/siteline_api` is out of date.

## App icon

The icon's source is `app/assets/icon/siteline.svg`. The PNGs next to it are what each platform starts from: `icon.png` (square), `foreground.png` (Android's adaptive icon, on the brand orange) and `macos.png` (with the margin macOS icons have). After changing them, `dart run flutter_launcher_icons` in `app/` makes every platform's icon.

## Signing

Releases sign the Android app and the Windows installer with the app's own keys, kept as GitHub secrets (`ANDROID_KEYSTORE`, `WINDOWS_CERTIFICATE` and `SIGNING_PASSWORD`). `scripts/create-signing-keys.sh` makes them once and sets the secrets; it needs a JDK's `keytool`, `openssl` and a signed-in `gh`. Back up the folder it writes: Android accepts an update only from the same key. A release fails if the secrets are missing; pull requests without them, such as Dependabot's, build with Android's debug key and an unsigned MSIX. Local builds use the debug key.

## Releases

Every pull request merged into `main` is released automatically: the version goes up by a patch, or by a minor or major version with the `release:minor` or `release:major` label, and `skip-release` releases nothing. The release then builds the app for every platform from the merged code and attaches the files (see [Download](download.md)), signed as described in [Signing](#signing).
