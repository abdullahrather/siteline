# Backups, monitoring and security

`docker compose up` also starts a scheduler, which backs up every night at 02:00 and checks the server every five minutes.

## Backups

Each backup is one ZIP in `server/storage/app/backups`: the database (`pg_dump`) and every stored photo and signature, encrypted with AES-256 under the app key. The latest 14 are kept. Copy them somewhere else as well, such as another disk or another machine, and keep a copy of `APP_KEY`: a backup can only be restored by a server with the same key.

```bash
docker compose run --rm server php artisan siteline:backup                    # one now
docker compose run --rm server php artisan siteline:restore storage/app/backups/siteline-2026-12-14-020000.zip
```

A restore replaces every company, job, photo and signature with what's in the backup, after asking. It's all or nothing: if the database part fails, nothing changes.

## Monitoring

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
