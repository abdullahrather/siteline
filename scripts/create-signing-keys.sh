#!/usr/bin/env bash
# Creates the keys that sign Siteline's releases and stores them as GitHub secrets, so CI signs
# the Android APK and the Windows installer. Run it once, from the repo, with gh signed in:
#
#   scripts/create-signing-keys.sh [folder]      (default folder: ~/siteline-signing)
#
# The folder keeps the keys and their password. Back it up somewhere safe, away from this
# computer: an Android update is accepted only when it's signed with the same key, so if the key
# is lost, people must uninstall the app to get a new version. Nothing secret is printed.
#
# Needs keytool (from a JDK), openssl and gh.
set -euo pipefail

folder="${1:-$HOME/siteline-signing}"
repo="abdullahrather/siteline"

for tool in keytool openssl gh; do
  command -v "$tool" >/dev/null || { echo "$tool is missing." >&2; exit 1; }
done
if [ -e "$folder" ]; then
  echo "$folder already exists. Keys are made once; to replace them, move that folder away first." >&2
  exit 1
fi

mkdir -m 700 "$folder"
umask 077
SIGNING_PASSWORD="$(openssl rand -hex 24)"
export SIGNING_PASSWORD
printf '%s\n' "$SIGNING_PASSWORD" > "$folder/password.txt"

# Android: the app's signing key, valid for about 27 years.
keytool -genkeypair -keystore "$folder/android.jks" -storetype PKCS12 -alias siteline \
  -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Siteline" \
  -storepass:env SIGNING_PASSWORD -keypass:env SIGNING_PASSWORD 2>/dev/null

# Windows: a self-made code signing certificate. Its subject must match `publisher` in
# app/pubspec.yaml (msix_config).
openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 -nodes \
  -keyout "$folder/windows-key.pem" -out "$folder/windows.cer" -subj "/CN=Siteline" \
  -addext "keyUsage=critical,digitalSignature" -addext "extendedKeyUsage=codeSigning" \
  -addext "basicConstraints=critical,CA:FALSE" 2>/dev/null
openssl pkcs12 -export -inkey "$folder/windows-key.pem" -in "$folder/windows.cer" \
  -out "$folder/windows.pfx" -passout env:SIGNING_PASSWORD
rm "$folder/windows-key.pem"

base64 -w0 "$folder/android.jks" | gh secret set ANDROID_KEYSTORE -R "$repo"
base64 -w0 "$folder/windows.pfx" | gh secret set WINDOWS_CERTIFICATE -R "$repo"
printf '%s' "$SIGNING_PASSWORD" | gh secret set SIGNING_PASSWORD -R "$repo"

echo "Done. The secrets ANDROID_KEYSTORE, WINDOWS_CERTIFICATE and SIGNING_PASSWORD are set on $repo."
echo "Back up $folder now, and keep it private."
