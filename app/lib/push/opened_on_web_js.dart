import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The job of each notification tapped while the app is open in a tab: the service worker
/// (`web/firebase-messaging-sw.js`) brings the tab forward and says which job.
Stream<String> openedOnWeb() {
  late final StreamController<String> controller;
  final listener = ((web.MessageEvent event) {
    if (event.data.dartify() case {'type': 'open-job', 'job_id': final String jobId}) {
      controller.add(jobId);
    }
  }).toJS;
  final workers = web.window.navigator.serviceWorker;
  controller = StreamController<String>(
    onListen: () => workers.addEventListener('message', listener),
    onCancel: () => workers.removeEventListener('message', listener),
  );
  return controller.stream;
}
