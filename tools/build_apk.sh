#!/usr/bin/env bash
# Builds an installable APK for quick testing on your phone.  Usage: ./tools/build_apk.sh
set -e
cd "$(dirname "$0")/.."
flutter pub get
flutter build apk --release
echo "DONE ->  build/app/outputs/flutter-apk/app-release.apk"
