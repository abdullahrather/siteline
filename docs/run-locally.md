# Run it locally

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
