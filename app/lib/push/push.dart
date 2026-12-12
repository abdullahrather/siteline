import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../router.dart';
import 'opened_on_web.dart' if (dart.library.js_interop) 'opened_on_web_js.dart';

/// Firebase's settings, given at build time: `--dart-define-from-file=firebase.json` (see the
/// README). Without them, push notifications are off.
const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
const _androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
const _vapidKey = String.fromEnvironment('FIREBASE_VAPID_KEY');

/// A device's push notifications, as far as the app needs them. Tests replace it.
abstract interface class PushMessaging {
  sl.PushTokenStoreRequestPlatformEnum get platform;

  /// Whether the person allowed notifications: true, false when they said no, or null when
  /// they weren't asked yet.
  Future<bool?> allowed();

  /// Asks the person to allow notifications. True when they do.
  Future<bool> askPermission();

  /// The device's token, for the server to address it.
  Future<String?> token();

  Stream<String> get tokenRefreshed;

  /// The job of each notification the person taps.
  Stream<String> get openedJobIds;

  /// The job of the notification that started the app, if one did.
  Future<String?> openedJobIdAtLaunch();

  /// Throws the device's token away, so notifications for the person signed out stop.
  Future<void> forget();
}

/// Push through Firebase Cloud Messaging, on Android and the web. Null elsewhere, or when the
/// build has no Firebase settings.
final pushMessagingProvider = Provider<PushMessaging?>((ref) {
  if (_apiKey.isEmpty) return null;
  if (kIsWeb) return FirebasePush(sl.PushTokenStoreRequestPlatformEnum.web, _webAppId);
  if (defaultTargetPlatform == TargetPlatform.android) {
    return FirebasePush(sl.PushTokenStoreRequestPlatformEnum.android, _androidAppId);
  }
  return null;
});

class FirebasePush implements PushMessaging {
  FirebasePush(this.platform, this._appId);

  @override
  final sl.PushTokenStoreRequestPlatformEnum platform;
  final String _appId;

  late final Future<FirebaseMessaging> _messaging = Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _senderId,
      projectId: _projectId,
    ),
  ).then((_) => FirebaseMessaging.instance);

  @override
  Future<bool?> allowed() async {
    final settings = await (await _messaging).getNotificationSettings();
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => true,
      // Android can ask again after a "no"; a browser can't.
      AuthorizationStatus.denied => kIsWeb ? false : null,
      AuthorizationStatus.deniedPermanently => false,
      AuthorizationStatus.notDetermined => null,
    };
  }

  @override
  Future<bool> askPermission() async {
    final settings = await (await _messaging).requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // Registration tokens, which FCM's HTTP v1 API sends to. firebase_messaging 17 deprecates
  // them for installation IDs (register() and onRegistered); they keep working meanwhile.
  @override
  Future<String?> token() async =>
      // ignore: deprecated_member_use
      (await _messaging).getToken(vapidKey: kIsWeb ? _vapidKey : null);

  @override
  Stream<String> get tokenRefreshed =>
      // ignore: deprecated_member_use
      Stream.fromFuture(_messaging).asyncExpand((messaging) => messaging.onTokenRefresh);

  @override
  Stream<String> get openedJobIds => kIsWeb
      ? openedOnWeb()
      : Stream.fromFuture(_messaging).asyncExpand(
          (_) => FirebaseMessaging.onMessageOpenedApp
              .map((message) => message.data['job_id'])
              .whereType<String>(),
        );

  @override
  Future<String?> openedJobIdAtLaunch() async {
    if (kIsWeb) return null; // The notification opens the job's address.
    final message = await (await _messaging).getInitialMessage();
    return message?.data['job_id'] as String?;
  }

  @override
  // ignore: deprecated_member_use
  Future<void> forget() async => (await _messaging).deleteToken();
}

extension<T> on Stream<T> {
  Stream<S> whereType<S>() => where((value) => value is S).cast<S>();
}

enum PushState {
  /// Not on this platform or build.
  unavailable,

  /// The person can turn notifications on.
  off,
  on,

  /// The person said no; only the device's settings can change that.
  blocked,
}

/// Push notifications for the signed-in person on this device: registers the device with the
/// server and opens the job of a tapped notification.
final pushProvider = AsyncNotifierProvider.autoDispose<PushController, PushState>(
  PushController.new,
);

class PushController extends AsyncNotifier<PushState> {
  PushMessaging? get _push => ref.read(pushMessagingProvider);

  @override
  Future<PushState> build() async {
    final token = ref.watch(authProvider.select((auth) => auth.value?.token));
    final push = _push;
    if (token == null || push == null) return PushState.unavailable;

    final subscriptions = [
      push.tokenRefreshed.listen((token) => unawaited(_register(push, token))),
      push.openedJobIds.listen(_openJob),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    if (await push.openedJobIdAtLaunch() case final jobId?) _openJob(jobId);

    switch (await push.allowed()) {
      case true:
        unawaited(_registerDevice(push));
        return PushState.on;
      case false:
        return PushState.blocked;
      case null:
        return PushState.off;
    }
  }

  /// Asks to allow notifications, and registers the device when the person does.
  Future<void> turnOn() async {
    final push = _push;
    if (push == null) return;
    if (!await push.askPermission()) {
      // On Android the person may be asked again; otherwise only the settings can change it.
      state = AsyncData(await push.allowed() == false ? PushState.blocked : PushState.off);
      return;
    }
    state = const AsyncData(PushState.on);
    await _registerDevice(push);
  }

  void _openJob(String jobId) {
    if (ref.mounted) unawaited(ref.read(routerProvider).push('/jobs/$jobId'));
  }

  Future<void> _registerDevice(PushMessaging push) async {
    try {
      if (await push.token() case final token?) await _register(push, token);
    } on Exception {
      // No token now, as without a connection: the next start tries again.
    }
  }

  Future<void> _register(PushMessaging push, String token) async {
    // Notifications are written in the device's language, as the app is: the first it knows.
    final language = WidgetsBinding.instance.platformDispatcher.locales
        .map((locale) => locale.languageCode)
        .firstWhere((code) => code == 'en' || code == 'de', orElse: () => 'en');
    if (!ref.mounted) return; // Signed out meanwhile.
    try {
      await Api.send(
        () => ref
            .read(apiProvider)
            .pushTokens
            .pushTokenStore(
              sl.PushTokenStoreRequest(
                token: token,
                platform: push.platform,
                locale: language == 'de'
                    ? sl.PushTokenStoreRequestLocaleEnum.de
                    : sl.PushTokenStoreRequestLocaleEnum.en,
              ),
            ),
      );
    } on ApiException {
      // Offline or signed out meanwhile: the next start registers it.
    }
  }
}
