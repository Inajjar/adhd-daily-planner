#!/bin/zsh
# Captures raw App Store screenshots on the iPhone 17 Pro Max simulator.
# Usage: store/capture_screenshots.sh   (from the project root)
# Then:  python3 -I store/render_screenshots.py
set -e
cd "$(dirname "$0")/.."

DEVICE="iPhone 17 Pro Max"
UDID=$(xcrun simctl list devices available | grep "$DEVICE (" | head -1 | grep -oE '[0-9A-F-]{36}')
BUNDLE=com.aldebaran.adhddailyplanner

# Clean boot: clears any system alert left on screen by a previous run.
xcrun simctl shutdown "$UDID" 2>/dev/null || true
xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b >/dev/null
# English UI and 12h clock, like a US device ("9:41", not "09:41").
if [[ "$(xcrun simctl spawn "$UDID" defaults read -g AppleLocale 2>/dev/null)" != "en_US" ]]; then
  xcrun simctl spawn "$UDID" defaults write -g AppleLanguages -array en
  xcrun simctl spawn "$UDID" defaults write -g AppleLocale en_US
  xcrun simctl shutdown "$UDID"; xcrun simctl boot "$UDID"
  xcrun simctl bootstatus "$UDID" -b >/dev/null
fi
# Fresh install + no saved Firebase login, so onboarding starts from zero.
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null || true
xcrun simctl keychain "$UDID" reset
xcrun simctl status_bar "$UDID" override --time 9:41 --dataNetwork wifi \
  --wifiBars 3 --cellularMode active --cellularBars 4 \
  --batteryState charged --batteryLevel 100
# Auto-dismiss the notification permission prompt.
xcrun simctl privacy "$UDID" grant notifications "$BUNDLE" 2>/dev/null || true

mkdir -p store/raw
flutter test integration_test/screenshots_test.dart -d "$UDID" --timeout=none \
  --dart-define=DEMO_DATA=true --dart-define=DEMO_PREMIUM=true \
  --dart-define-from-file=revenuecat_config.json 2>&1 |
while IFS= read -r line; do
  print -r -- "$line"
  if [[ "$line" == *SHOT:* ]]; then
    name=${line##*SHOT:}
    xcrun simctl io "$UDID" screenshot --type=png "store/raw/${name}.png" >/dev/null 2>&1
    print -r -- ">> captured store/raw/${name}.png"
  fi
done

# `flutter test` leaves ios/Flutter/Generated.xcconfig pointing at a temp test
# entry point with the DEMO_* flags on. Restore the release config so an Xcode
# archive builds the real app.
flutter build ios --config-only --release \
  --dart-define-from-file=revenuecat_config.json >/dev/null
print -r -- ">> restored release Xcode config"
