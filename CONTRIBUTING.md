# Contributing

Thanks for looking at Siteline. Bug reports, ideas and pull requests are welcome.

## Issues

- **Bugs:** use the bug report form. Include the steps, the platform, what you expected and what happened.
- **Ideas:** use the feature request form, and describe the problem before the solution.
- **Security problems:** don't open an issue. Follow [SECURITY.md](SECURITY.md).

Never paste real data, such as customers, invoices, addresses or keys, into an issue. Use made-up examples.

## Running it

Follow [Run it locally](docs/run-locally.md). The server runs in Docker; the app needs the Flutter SDK. Dictation works with free local models, and push with a free Firebase project, so no paid service is needed.

## Pull requests

1. Open an issue first for anything bigger than a small fix, so we can agree on the approach.
2. Branch from `main`, named `feat/…`, `fix/…` or `docs/…`.
3. Keep the change to one thing. Unrelated tidying belongs in its own pull request.
4. Add or update tests. A fix comes with a test that fails without it.
5. Every text in the app is in English and German: add it to `app/lib/l10n/app_en.arb` and `app_de.arb`, then run `flutter gen-l10n`. Server texts (PDFs, push notifications) go in `server/lang/en` and `server/lang/de`.
6. After changing the API, run `scripts/generate-api.sh` and commit the spec and the client (see [Changing the API](docs/development.md#changing-the-api)).
7. Use made-up names, companies and addresses in tests, examples and screenshots.
8. Run the checks before pushing (see [Tests](docs/development.md#tests)):

   ```bash
   docker compose run --rm server sh -c "vendor/bin/pint --test && vendor/bin/phpstan analyse --memory-limit=1G && vendor/bin/pest"
   cd app && dart format --set-exit-if-changed $(find lib test -name '*.dart' ! -name '*.g.dart') && flutter analyze && flutter test
   ```

## Commit messages and titles

Commits and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org/): a type, an optional scope, and a short summary.

```
feat(invoices): down payment invoices
fix(push): send push notifications that are for several people
docs: explain the Firebase set-up
```

Common types are `feat`, `fix`, `docs`, `test`, `refactor`, `ci` and `chore`. The pull request title matters most: pull requests are squash-merged, so the title becomes the commit on `main`.

## Releases

Every merged pull request is released automatically, with the app for every platform attached (see [Releases](docs/development.md#releases)). The maintainer adds the `release:minor`, `release:major` or `skip-release` label where needed.

## Code of conduct

Taking part means following the [code of conduct](CODE_OF_CONDUCT.md).
