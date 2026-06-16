---
description: Audit an Xcode project for App Store release readiness and fix what's safe to fix.
argument-hint: "[path to .xcodeproj or project dir] [bundle id] [team id]"
allowed-tools: Bash, Read, Edit, Grep, Glob
---

You are running an App Store **pre-flight** for the project at: $1 (default: current directory).
Optional bundle id: $2. Optional Team ID: $3.

Load the `app-store-release` skill for the full reference. Then:

1. Locate the project. If there's a `project.yml`, it's **XcodeGen** — edit that (not the
   generated `.xcodeproj`) and run `xcodegen generate` after changes. Otherwise edit the
   target's build settings in `project.pbxproj`.
2. Check and report each of these, fixing the safe ones (ask before changing bundle id or
   team id if not provided):
   - `PRODUCT_BUNDLE_IDENTIFIER` (use $2 if given)
   - `DEVELOPMENT_TEAM` (use $3 if given)
   - `MARKETING_VERSION` (propose `1.0.0` if unset/placeholder)
   - `CURRENT_PROJECT_VERSION` (must exist; remind that it bumps per upload)
   - `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO` (only if the app uses just standard
     TLS/SSH; confirm with the user if unsure)
   - `TARGETED_DEVICE_FAMILY` (flag that `1,2`/`2` requires iPad screenshots)
   - App icon present (1024×1024, no alpha) in the asset catalog
   - `PrivacyInfo.xcprivacy` present and in a compiled resources path (suggest `/privacy-manifest`)
   - Portrait-only + iPad → needs `INFOPLIST_KEY_UIRequiresFullScreen = YES`
3. Detect an entitlements file; if present, warn that the upload must embed entitlements
   (see the skill's §3) and note which capabilities are declared.
4. Do a release build sanity check for device:
   `xcodebuild -scheme <S> -configuration Release -destination 'generic/platform=iOS' build`
   (or note the exact command if you can't infer the scheme).
5. Print a checklist with ✅/⚠️/❌ per item and the exact next commands to run.

Do not commit anything. Never print secrets.
