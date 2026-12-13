{{flutter_js}}
{{flutter_build_config}}

// Siteline's own worker (app_worker.js) keeps the app's files, so the installed web app opens
// offline. Flutter's worker isn't registered: it only removes itself.
async function keepForOffline() {
  if (!('serviceWorker' in navigator)) return;
  try {
    await navigator.serviceWorker.register('app_worker.js');
    // On the first visit, the app waits until the worker handles this page, so every file it
    // loads is kept. A worker that never takes over can't hold the app up for long.
    if (!navigator.serviceWorker.controller) {
      await Promise.race([
        new Promise((resolve) => navigator.serviceWorker.addEventListener('controllerchange', resolve, { once: true })),
        new Promise((resolve) => setTimeout(resolve, 3000)),
      ]);
    }
  } catch (error) {
    console.warn('The app will not open offline:', error);
  }
}

keepForOffline().then(() => _flutter.loader.load());
