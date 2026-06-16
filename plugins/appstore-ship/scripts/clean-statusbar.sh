#!/usr/bin/env bash
# Override the iOS Simulator status bar for clean App Store screenshots (9:41, full
# signal/wifi/battery). Apple's convention.
#
# Usage: clean-statusbar.sh "iPhone 17 Pro Max"
set -euo pipefail
DEVICE="${1:?Usage: clean-statusbar.sh \"<simulator device name or udid>\"}"

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl status_bar "$DEVICE" override \
  --time "9:41" \
  --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3
echo "Status bar overridden on: $DEVICE"
echo "(Clear later with: xcrun simctl status_bar \"$DEVICE\" clear)"
