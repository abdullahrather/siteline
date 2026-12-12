#!/usr/bin/env bash
# Exports the server's OpenAPI spec and generates the app's Dart client from it.
# Run it after changing the API; CI runs it too and fails if either is out of date.
# Scramble reads model types from the database, so it needs a migrated one.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -n "${CI:-}" ]; then
  (cd server && php artisan scramble:export --path=openapi.json)
else
  docker compose run --rm server php artisan scramble:export --path=openapi.json
fi

out=app/packages/siteline_api
find "$out" -mindepth 1 ! -name .openapi-generator-ignore -delete
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/repo" openapitools/openapi-generator-cli:v7.28.0 generate \
  --input-spec /repo/server/openapi.json \
  --generator-name dart \
  --output "/repo/$out" \
  --additional-properties pubName=siteline_api \
  > /dev/null
rm -rf "$out/.openapi-generator"
