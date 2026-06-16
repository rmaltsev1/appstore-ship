---
description: Capture App Store screenshots from the iOS Simulator at the required sizes.
argument-hint: "[scheme or app bundle id] [size: 6.9|6.5|ipad13]"
allowed-tools: Bash, Read, Edit, Write, Glob
---

Capture App Store screenshots for: $1. Target size: $2 (default 6.9").

Load the `app-store-release` skill (§4). Then:

1. Pick the simulator + target pixels:
   - `6.9` → "iPhone 17 Pro Max", 1320×2868
   - `6.5` → a 6.5"/6.7" device, 1284×2778
   - `ipad13` → "iPad Pro 13-inch (M5)", 2064×2752
2. Build a Debug simulator build, boot the device, `open -a Simulator`, install + launch.
3. Set a clean status bar: run `${CLAUDE_PLUGIN_ROOT}/scripts/clean-statusbar.sh "<device name>"`.
4. Capture each key screen with `xcrun simctl io "<device>" screenshot <n>_<name>.png`,
   navigating between captures. If the app needs data or specific screens and there's no
   tap automation, propose adding temporary `#if DEBUG`, launch-env-gated seed/deep-link
   hooks (passed via `SIMCTL_CHILD_<VAR>=1 xcrun simctl launch ...`) so capture is
   deterministic and tap-free; offer to remove them afterward.
5. Read each PNG back to confirm it shows the right screen and real data.
6. Save into `screenshots/<size>/` and verify exact dimensions with `sips`. If you need
   another size, generate it with
   `${CLAUDE_PLUGIN_ROOT}/scripts/resize-screenshots.sh screenshots/6.9 screenshots/6.5 1284 2778`.

Aim for 4–6 strong, real screens (a marketing/hero shot first is optional). Note: only one
iPhone size slot is required in App Store Connect.
