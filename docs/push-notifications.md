# Push notifications

Push goes through Firebase Cloud Messaging, which is free. It's off until you connect your own Firebase project. Without one, the app still shows notifications in its bell.

1. In the [Firebase console](https://console.firebase.google.com), create a project. Add an Android app with the package name `com.abdullahrather.siteline`, and a web app.
2. Under **Project settings → Cloud Messaging → Web Push certificates**, generate a key pair. Copy the public key.
3. Under **Project settings → Service accounts**, generate a private key. Save it as `server/storage/app/private/firebase.json`, which is never committed. In `server/.env`, set `FCM_CREDENTIALS=/app/storage/app/private/firebase.json` (the path inside the container).
4. Put the app's Firebase settings in `app/firebase.json`, which is never committed either. The values come from the two apps' settings in the console:

   ```json
   {
     "FIREBASE_API_KEY": "…",
     "FIREBASE_PROJECT_ID": "…",
     "FIREBASE_SENDER_ID": "…",
     "FIREBASE_ANDROID_APP_ID": "1:…:android:…",
     "FIREBASE_WEB_APP_ID": "1:…:web:…",
     "FIREBASE_VAPID_KEY": "…"
   }
   ```

5. Run or build the app with them: `flutter run --dart-define-from-file=firebase.json`.

On the notifications screen, people turn push on for their device. Android 12 and older allow it without asking. Signing out stops push on that device. Browsers need the web app served over HTTPS, or from `localhost`, and at the root of its domain, where `web/firebase-messaging-sw.js` shows the notifications. iOS push isn't set up, because it needs Apple's paid developer account.
