import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteline_api/api.dart' as sl;
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../local/sync.dart';

/// Opens a WebSocket to [url]. Tests replace it.
final liveSocketProvider = Provider<Future<StreamChannel<dynamic>> Function(Uri url)>(
  (ref) => (url) async {
    final socket = WebSocketChannel.connect(url);
    await socket.ready;
    return socket;
  },
);

/// Listens to the server while someone is signed in. When jobs change, the office's screens
/// load them again and a worker's device syncs; a new notification refreshes the bell.
final liveProvider = Provider.autoDispose<void>((ref) {
  final token = ref.watch(authProvider.select((auth) => auth.value?.token));
  final session = ref.read(authProvider).value;
  if (token == null || session == null) return;

  void jobsChanged() {
    if (session.managesWork) {
      ref
        ..invalidate(weekJobsProvider)
        ..invalidate(unscheduledJobsProvider)
        ..invalidate(jobProvider);
    } else {
      unawaited(ref.read(syncProvider.notifier).sync());
    }
  }

  final live = LiveConnection(
    api: ref.read(apiProvider),
    connect: ref.read(liveSocketProvider),
    channels: [
      'private-App.Models.User.${session.user.id}',
      if (session.managesWork) 'private-company.${session.user.company.id}',
    ],
    onEvent: (event) {
      switch (event) {
        case 'jobs.changed':
          jobsChanged();
        case 'notification':
          ref.invalidate(notificationsProvider);
          // Someone taken off a job isn't on its channel any more; this is how they hear of it.
          jobsChanged();
      }
    },
    // Whatever happened while the connection was down was missed: catch up.
    onReconnected: () {
      ref.invalidate(notificationsProvider);
      jobsChanged();
    },
  );
  unawaited(live.start());
  ref.onDispose(live.close);
});

/// A connection to the server's live updates (Reverb, which speaks the Pusher protocol).
///
/// It subscribes to private [channels], signed by the API, answers the server's pings, and
/// connects again after a pause, longer each time, when the connection drops or can't be made.
class LiveConnection {
  LiveConnection({
    required this.api,
    required this.connect,
    required this.channels,
    required this.onEvent,
    required this.onReconnected,
  });

  final Api api;
  final Future<StreamChannel<dynamic>> Function(Uri url) connect;
  final List<String> channels;
  final void Function(String event) onEvent;
  final void Function() onReconnected;

  StreamChannel<dynamic>? _socket;
  Timer? _retry;
  int _failures = 0;
  bool _subscribedBefore = false;
  bool _closed = false;

  Future<void> start() async {
    try {
      final server = await Api.call(api.live.live);
      if (_closed) return;
      final base = Uri.parse(api.client.basePath);
      final socket = await connect(
        Uri(
          scheme: server.scheme == sl.Live200ResponseSchemeEnum.https ? 'wss' : 'ws',
          host: base.host,
          port: server.port,
          path: '/app/${server.key}',
          queryParameters: {'protocol': '7', 'client': 'siteline', 'version': '1'},
        ),
      );
      if (_closed) return unawaited(socket.sink.close());
      _socket = socket;
      socket.stream.listen(
        (message) => _receive(socket, message),
        onDone: _lost,
        onError: (Object _) => _lost(),
        cancelOnError: true,
      );
    } on Exception {
      _lost();
    }
  }

  void close() {
    _closed = true;
    _retry?.cancel();
    unawaited(_socket?.sink.close());
  }

  void _receive(StreamChannel<dynamic> socket, Object? message) {
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(message! as String) as Map<String, dynamic>;
    } on Object {
      return; // Not a Pusher message.
    }
    switch (json['event']) {
      case 'pusher:connection_established':
        final data = jsonDecode(json['data'] as String) as Map<String, dynamic>;
        unawaited(_subscribe(socket, data['socket_id'] as String));
      case 'pusher:ping':
        socket.sink.add(jsonEncode({'event': 'pusher:pong', 'data': <String, Object>{}}));
      case final String event when !event.startsWith('pusher'):
        onEvent(event);
    }
  }

  Future<void> _subscribe(StreamChannel<dynamic> socket, String socketId) async {
    try {
      for (final channel in channels) {
        final auth = await api.authorizeChannel(socketId, channel);
        if (_closed) return;
        socket.sink.add(
          jsonEncode({
            'event': 'pusher:subscribe',
            'data': {'auth': auth, 'channel': channel},
          }),
        );
      }
    } on ApiException {
      // Can't sign the channels now: drop the connection and try again after a pause.
      return unawaited(socket.sink.close());
    }
    _failures = 0;
    if (_subscribedBefore) onReconnected();
    _subscribedBefore = true;
  }

  void _lost() {
    _socket = null;
    if (_closed) return;
    final delay = Duration(seconds: min(60, 2 << min(_failures, 5)));
    _failures++;
    _retry = Timer(delay, start);
  }
}
