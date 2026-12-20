#!/bin/bash
# Builds the iPad app for the simulator and takes App Store screenshots (13-inch iPad, 2064x2752).
# Needs a Mac with Xcode and XcodeGen (brew install xcodegen). Run: bash ios/build.sh
set -euo pipefail
cd "$(dirname "$0")"
xcodegen generate
xcodebuild -project JaguarsHub.xcodeproj -scheme JaguarsHub -configuration Debug \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build > build.log 2>&1 || {
    grep -E "error:|error -|: note:" build.log | sort -u | head -60; exit 1; }
grep -E "warning:" build.log | sort -u | head -20 || true
APP="build/Build/Products/Debug-iphonesimulator/JaguarsHub.app"
test -d "$APP"

if [ "${SCREENSHOTS:-1}" = "1" ]; then
  mkdir -p screenshots
  UDID=$(xcrun simctl list devices available -j | python3 -c '
import json,sys
d=json.load(sys.stdin)["devices"]
c=[x for r,l in d.items() if "iOS" in r for x in l if "iPad Pro 13-inch" in x["name"]]
print(c[-1]["udid"] if c else "")')
  if [ -z "$UDID" ]; then echo "No 13-inch iPad simulator; skipping screenshots"; exit 0; fi
  xcrun simctl boot "$UDID" || true
  xcrun simctl bootstatus "$UDID" -b
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 || true
  xcrun simctl install "$UDID" "$APP"
  for r in home trainHome schoolHome schedule; do
    xcrun simctl terminate "$UDID" com.jaguarshq.teamhub.ipad 2>/dev/null || true
    xcrun simctl launch "$UDID" com.jaguarshq.teamhub.ipad -JAEStartRoute "$r"
    case "$r" in home|schedule) sleep 35;; *) sleep 18;; esac
    xcrun simctl spawn "$UDID" launchctl list | grep -i teamhub || echo "WARNING: app not running for $r"
    ( xcrun simctl io "$UDID" screenshot "screenshots/ipad13-$r.png" ) & SP=$!
    for i in $(seq 1 150); do kill -0 $SP 2>/dev/null || break; sleep 1; done
    kill $SP 2>/dev/null && echo "WARNING: screenshot for $r timed out" || true
  done
  ls -la screenshots
  find ~/Library/Logs/DiagnosticReports -name "JaguarsHub*" -mmin -30 -exec head -60 {} \; 2>/dev/null || true
fi
