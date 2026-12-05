#!/usr/bin/env bash
# Run once from this folder: generates the android/ios/... platform folders,
# adds the INTERNET permission (needed for the quote API in release builds), installs packages.
set -e
flutter create --org com.example --project-name smart_habit_tracker .
MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$MANIFEST"
fi
flutter pub get
echo "Done. Run: flutter run"
