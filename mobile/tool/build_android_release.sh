#!/usr/bin/env bash
# Builds a signed release Android App Bundle (.aab) and APK.
#
# Usage:
#   bash mobile/tool/build_android_release.sh https://<api-host>/api/v1
#
# Requirements:
#   - Android SDK (platform 36, build tools 36, NDK 28.2) and JDK 25
#   - Flutter 3.50.4 with its Android toolchain checked by `flutter doctor`
#   - mobile/android/key.properties and the upload keystore (see key.properties.example)
set -euo pipefail

API_BASE_URL="${1:-${API_BASE_URL:-}}"
if [[ -z "$API_BASE_URL" ]]; then
  echo "Usage: bash mobile/tool/build_android_release.sh https://<api-host>/api/v1" >&2
  exit 2
fi
if [[ "$API_BASE_URL" != https://* ]]; then
  echo "API_BASE_URL must start with https:// (cleartext HTTP is blocked in release builds)." >&2
  exit 2
fi

cd "$(dirname "$0")/.."
if [[ ! -f android/key.properties ]]; then
  echo "Missing mobile/android/key.properties. Copy key.properties.example and fill in the upload key details." >&2
  exit 2
fi

flutter pub get
SYMBOLS="build/symbols"
mkdir -p "$SYMBOLS"

flutter build appbundle --release \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --obfuscate --split-debug-info="$SYMBOLS"

flutter build apk --release \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --obfuscate --split-debug-info="$SYMBOLS"

echo "AAB: mobile/build/app/outputs/bundle/release/app-release.aab"
echo "APK: mobile/build/app/outputs/flutter-apk/app-release.apk"
echo "Symbols for crash deobfuscation: mobile/$SYMBOLS"
