// Keeps the app's own files so the installed web app opens without a connection, as on a job
// site with no signal. Each file comes from the network when it can, so an update shows at once,
// and from the copy kept here when it can't. Calls to the Siteline API are never kept.
const cacheName = 'siteline-app';
// Flutter's engine and fonts come from Google's servers.
const hosts = [self.location.host, 'www.gstatic.com', 'fonts.gstatic.com'];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  // The page and this script loaded before the worker ran, so they are kept now.
  event.waitUntil(caches.open(cacheName).then((cache) => cache.addAll(['./', 'flutter_bootstrap.js'])));
});

self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  const isApi = url.pathname.includes('/api/') || request.headers.has('Authorization');
  if (request.method !== 'GET' || !hosts.includes(url.host) || isApi) return;
  event.respondWith(
    fetch(request)
      .then((response) => {
        if (response.ok) {
          const copy = response.clone();
          event.waitUntil(caches.open(cacheName).then((cache) => cache.put(request, copy)));
        }
        return response;
      })
      .catch(() => caches.match(request).then((kept) => kept || Response.error())),
  );
});
