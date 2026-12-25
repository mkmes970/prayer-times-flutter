#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$ROOT_DIR/mobile/prayer_times"
KEYSTORE_PATH="$APP_DIR/android/app/release-upload.jks"
KEY_ALIAS="prayer-times-upload"
OUTPUT_DIR="$ROOT_DIR/generated-artifacts/prayer-times-play-release"

if [[ -z "${PRAYER_TIMES_ANDROID_UPLOAD_PASSWORD:-}" ]]; then
  echo "Missing Replit Secret: PRAYER_TIMES_ANDROID_UPLOAD_PASSWORD" >&2
  exit 1
fi

umask 077
mkdir -p "$(dirname "$KEYSTORE_PATH")"

export ANDROID_UPLOAD_KEY_PASSWORD="$PRAYER_TIMES_ANDROID_UPLOAD_PASSWORD"
export ANDROID_UPLOAD_STORE_PASSWORD="$PRAYER_TIMES_ANDROID_UPLOAD_PASSWORD"
export ANDROID_UPLOAD_KEY_ALIAS="$KEY_ALIAS"
export ANDROID_UPLOAD_KEYSTORE_PATH="$KEYSTORE_PATH"

if [[ ! -f "$KEYSTORE_PATH" ]]; then
  keytool -genkeypair \
    -noprompt \
    -storetype JKS \
    -keystore "$KEYSTORE_PATH" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Prayer Times Upload" \
    -storepass:env ANDROID_UPLOAD_STORE_PASSWORD \
    -keypass:env ANDROID_UPLOAD_KEY_PASSWORD
fi

keytool -list \
  -storetype JKS \
  -keystore "$KEYSTORE_PATH" \
  -alias "$KEY_ALIAS" \
  -storepass:env ANDROID_UPLOAD_STORE_PASSWORD >/dev/null

bash "$ROOT_DIR/scripts/bootstrap-prayer-times-android.sh"
cd "$APP_DIR"
flutter pub get --enforce-lockfile
flutter build appbundle --release --no-pub

mkdir -p "$OUTPUT_DIR"
AAB_PATH="$APP_DIR/build/app/outputs/bundle/release/app-release.aab"
cp "$AAB_PATH" "$OUTPUT_DIR/app-release.aab"
jarsigner -verify -certs "$OUTPUT_DIR/app-release.aab" \
  > "$OUTPUT_DIR/signature-verification.txt" 2>&1
grep -qi "jar verified" "$OUTPUT_DIR/signature-verification.txt"
keytool -printcert -jarfile "$OUTPUT_DIR/app-release.aab" \
  > "$OUTPUT_DIR/upload-certificate.txt"

printf 'AAB: %s\n' "$OUTPUT_DIR/app-release.aab"
printf 'Alias: %s\n' "$KEY_ALIAS"
printf 'Signature verification: passed\n'
