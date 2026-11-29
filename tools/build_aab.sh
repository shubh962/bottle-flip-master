#!/usr/bin/env bash
# Builds the Play Store bundle.  Usage: ./tools/build_aab.sh
set -e
cd "$(dirname "$0")/.."
flutter pub get
flutter build appbundle --release
echo
echo "DONE ->  build/app/outputs/bundle/release/app-release.aab   (upload this file to Google Play Console)"
