---
description: Generate a PrivacyInfo.xcprivacy manifest from the app's actual API usage.
argument-hint: "[path to app source dir]"
allowed-tools: Bash, Read, Edit, Write, Grep, Glob
---

Generate `PrivacyInfo.xcprivacy` for the app at: $1 (default: current directory).

1. Determine data collection: grep the source for analytics/ads/tracking SDKs and network
   telemetry. For a no-backend / no-analytics app, set `NSPrivacyTracking=false`,
   `NSPrivacyTrackingDomains=[]`, `NSPrivacyCollectedDataTypes=[]`. If it *does* collect
   data, ask the user what's collected and add the right `NSPrivacyCollectedDataTypes`.
2. Detect **required-reason APIs** in the app's own code and add an `NSPrivacyAccessedAPITypes`
   entry with the correct reason for each found:
   - `UserDefaults` → `NSPrivacyAccessedAPICategoryUserDefaults`, reason `CA92.1`
   - File timestamp (`.modificationDate`, `stat`) → `...FileTimestamp`, `C617.1`
   - System boot time (`systemUptime`) → `...SystemBootTime`, `35F9.1`
   - Disk space → `...DiskSpace`, `E174.1`
   - Active keyboard → `...ActiveKeyboard`, `54BD.1`
   Start from `${CLAUDE_PLUGIN_ROOT}/templates/PrivacyInfo.xcprivacy` and trim to what's used.
3. Write the file into a path that gets **compiled into the bundle** (for XcodeGen, a folder
   under `sources:`; otherwise the app target's resources). Run `xcodegen generate` if needed.
4. Build, then verify it shipped:
   `ls "<DerivedData or archive>/.../<App>.app/PrivacyInfo.xcprivacy"`.

Show the final manifest and where you placed it.
