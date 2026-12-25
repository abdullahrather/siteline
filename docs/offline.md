# Offline and sync

Workers' apps keep their jobs in a local SQLite database (Drift; on the web, SQLite in WebAssembly). Office screens work online.

- **Sync:** every 30 seconds, when the app opens and on pull-to-refresh, the app first sends its outbox, oldest change first, then asks `GET /api/sync?since=<cursor>` for the jobs changed since the last sync. The answer also lists every job the device should keep, so jobs that were deleted, reassigned or are now outside the window disappear.
- **Conflicts:** a status change or a tick carries the time it was made. The later change wins, whether it was made on a device or in the office. A device clock that runs ahead counts as the server's current time.
- **Time entries, materials and photos** get their ID on the device, so sending one again saves the same one, and deleting one that's already gone is fine. People change only their own time, materials and photos.
- **Uploads:** photos and signatures wait in the outbox, with their image, and are uploaded while the app is open, oldest first. A photo deleted before it was uploaded never leaves the device. Uploaded images are fetched from the server when shown, so they need a connection. The server keeps them on its local disk (`storage/app/private/jobs/<job id>`) and serves them only to people who can see the job.
- **Rejected changes:** a change for a job that was deleted or given to someone else is dropped, and the app says so.
- **Signing out** removes the jobs and any changes not sent yet from the device; the app asks first if there are any.

On the web, Drift needs `app/web/sqlite3.wasm` (from sqlite3.dart 3.9.3) and `app/web/drift_worker.js` (from drift 2.36.0). Replace both when those packages are upgraded. The web app's own files are kept by `app/web/app_worker.js`, which takes each from the network when it can and from its saved copy when it can't, so the web app opens offline too.
