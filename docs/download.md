# Download

Each [release](https://github.com/abdullahrather/siteline/releases) has the app attached:

| Platform | File | Notes |
|---|---|---|
| Android | `siteline-android-….apk` | Install it directly ("install unknown apps" must be allowed). Every release is signed with the same key, so a new version installs over the old one. |
| Windows | `siteline-windows-…-x64.msix` | Installer. Windows trusts it once you add the app's certificate: open `siteline-windows-certificate.cer`, choose Install Certificate → Local Machine → Place all certificates in "Trusted People". Then open the `.msix`. |
| Windows | `siteline-windows-…-x64.zip` | No install: unzip and run `siteline.exe`. |
| macOS | `siteline-macos-….dmg` | Open it and drag Siteline into Applications. It isn't signed with an Apple certificate, so macOS blocks it the first time; allow it under System Settings → Privacy & Security → Open Anyway. |
| Linux | `siteline-linux-…-x86_64.AppImage` | Make it executable (`chmod +x`) and run it. Needs GTK 3 and libsecret, which most desktops have. |
| Linux | `siteline-linux-…-x64.tar.gz` | Unpack and run `siteline`. |
| Web | `siteline-web-….zip` | Static files for any web server. Served over HTTPS, it installs as an app: on an iPhone, open it in Safari and choose Share → Add to Home Screen; in Chrome or Edge, choose Install. Once opened, it opens again without a connection. |

iOS builds need Apple signing, so there's no iOS download yet; run it from source on a Mac.

The apps connect to `http://localhost:8100`, so they need the server from [Run it locally](run-locally.md) on the same computer. Android doesn't allow plain HTTP in release builds, so the APK needs a server with HTTPS.
