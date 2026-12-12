// Shows Siteline's push notifications on the web and opens the job when one is tapped.
// Firebase registers this file by its name; it needs no Firebase settings of its own.

self.addEventListener('push', (event) => {
  const message = event.data ? event.data.json() : {};
  const notification = message.notification || {};
  event.waitUntil(
    self.registration.showNotification(notification.title || 'Siteline', {
      body: notification.body,
      icon: 'icons/Icon-192.png',
      data: message.data || {},
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const jobId = event.notification.data.job_id;
  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then((tabs) => {
      // An open tab shows the job itself; otherwise a new one opens at the job.
      const tab = tabs.find((each) => new URL(each.url).origin === self.location.origin);
      if (tab) {
        if (jobId) tab.postMessage({ type: 'open-job', job_id: jobId });
        return tab.focus();
      }
      return clients.openWindow(jobId ? `/#/jobs/${jobId}` : '/');
    }),
  );
});
