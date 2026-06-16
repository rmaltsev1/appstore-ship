---
name: app-store-release
description: >
  Use when the user wants to release, ship, submit, or publish a native iOS/iPadOS/macOS
  app (Xcode / Swift / SwiftUI / XcodeGen) to the App Store or TestFlight — including
  configuring signing and versions, adding a privacy manifest, generating App Store
  screenshots, writing store metadata, deploying support/privacy pages, and archiving +
  uploading a build via the command line with an App Store Connect API key. Also covers
  common rejection/validation gotchas.
---

# Shipping a native app to the App Store (CLI-first)

This is an end-to-end playbook for taking a working Xcode app and getting it onto the App
Store, doing as much as possible from the command line. Pair it with the plugin's
commands: `/preflight`, `/privacy-manifest`, `/screenshots`, `/metadata`,
`/support-site`, `/upload`.

## Mental model: what only a human can do

The App Store Connect API **cannot create app records** — that's always a manual web step,
and a bundle ID is **immutable once the app record is created**. So the human must, in
the Apple Developer site + App Store Connect:

1. Register the **App ID** (Identifiers) for the exact bundle id.
2. Create the **app record** (pick that bundle id — permanent afterward).
3. Fill listing metadata, upload screenshots, set App Privacy + age rating, and **Submit**.

Everything else — project config, privacy manifest, screenshots, archiving, signing, and
the build **upload** — can be done from the CLI. Plan the work around this split and hand
the human a precise checklist for the web steps.

## Prerequisites

- Apple Developer Program membership; the **Team ID** (10 chars, e.g. `Z5RQ26LW79`).
- An **App Store Connect API key** for CLI upload: a `.p8` file + its **Key ID** + **Issuer ID**
  (App Store Connect → Users and Access → Integrations → keys, role "App Manager" or
  "Admin"). Treat the `.p8` as a secret: never print its contents or commit it; only read
  it from a path. It can be reused across apps and revoked later.
- Xcode + command line tools. `xcrun simctl`, `xcodebuild`, `sips` are used throughout.

## The pipeline

### 1. Project configuration (`/preflight`)

Set these build settings (in `project.pbxproj`, or `project.yml` if the project uses
**XcodeGen** — then run `xcodegen generate`):

- `PRODUCT_BUNDLE_IDENTIFIER` — the reverse-DNS id, e.g. `com.acme.MyApp`.
- `DEVELOPMENT_TEAM` — your Team ID.
- `MARKETING_VERSION` — the public version, e.g. `1.0.0`.
- `CURRENT_PROJECT_VERSION` — the build number; **bump it for every upload** (Apple rejects
  duplicate build numbers for the same version).
- `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO` — set this if the app only uses
  standard encryption (HTTPS/TLS, SSH). It's export-exempt, and this skips the yearly
  compliance prompt at upload. (If you use custom/non-standard crypto, do not set this.)
- `TARGETED_DEVICE_FAMILY` — `1` (iPhone), `2` (iPad), `1,2` (universal). **Important:** if
  you ship `2` (iPad), the App Store *requires* a separate iPad screenshot set. Going
  iPhone-only (`1`) for v1.0 is a common way to ship faster, with iPad in a later update.
- App icon: a 1024×1024 PNG (no alpha) in `Assets.xcassets/AppIcon.appiconset`.

Verify it builds for a real device target before going further:
`xcodebuild -scheme <S> -configuration Release -destination 'generic/platform=iOS' build`.

### 2. Privacy manifest (`/privacy-manifest`)

The App Store requires `PrivacyInfo.xcprivacy` for most apps. It must be bundled in the
app (place it where resources are compiled — for XcodeGen that means a path under
`sources:`, not a non-existent `resources:` key). Minimum for an app that collects nothing:

- `NSPrivacyTracking = false`, `NSPrivacyTrackingDomains = []`, `NSPrivacyCollectedDataTypes = []`.
- `NSPrivacyAccessedAPITypes` — declare each **required-reason API** your code (and SDKs)
  use. The most common is `UserDefaults` → category `NSPrivacyAccessedAPICategoryUserDefaults`,
  reason `CA92.1` ("access info from the app itself"). Others: file timestamp `C617.1`,
  system boot time `35F9.1`, disk space `E174.1`. Use the template at
  `templates/PrivacyInfo.xcprivacy`.

After building, confirm it's in the bundle:
`ls "$ARCHIVE/Products/Applications/<App>.app/PrivacyInfo.xcprivacy"`.

### 3. Entitlements gotcha (only if you have an entitlements file)

If the app has capabilities (Game Center, Push, iCloud, App Groups…), the entitlements
must end up embedded in the uploaded binary. The clean CLI path:

1. Archive **unsigned**: `xcodebuild archive ... CODE_SIGNING_ALLOWED=NO` (automatic signing
   otherwise tries to make a *development* profile and fails with "no devices" on a machine
   with no registered device).
2. Embed entitlements ad-hoc on the archived `.app` **before** export:
   `codesign -f -s - --entitlements <App>.entitlements --generate-entitlement-der <app>`
   then verify with `codesign -d --entitlements :- <app>`.
3. `xcodebuild -exportArchive` (destination=upload) re-signs for distribution and
   **preserves** the entitlements.

If the app has **no** entitlements file (plain app, Keychain access for your own app needs
none), skip this entirely — the upload is simpler.

### 4. Screenshots (`/screenshots`)

App Store Connect needs at least one iPhone size. Current accepted sizes (portrait):

- **6.9"** display: `1320 × 2868` (or `1290 × 2796`) — fill this slot and ASC scales down.
- **6.5"** display: `1284 × 2778` or `1242 × 2688`.
- **iPad 13"** (only if you ship iPad): `2064 × 2752` or `2048 × 2732`.

You only need to populate **one** iPhone slot. Capture flow:

1. Boot the matching simulator (6.9" = "iPhone 17 Pro Max"); `open -a Simulator`.
2. Clean status bar: `xcrun simctl status_bar <dev> override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3` (see `scripts/clean-statusbar.sh`).
3. Install + launch the app; navigate to each screen; capture with
   `xcrun simctl io <dev> screenshot out.png`.
4. To drive the app **tap-free** and deterministically, add temporary `#if DEBUG`,
   launch-env-gated hooks (read `ProcessInfo.processInfo.environment["MY_FLAG"]`, passed
   via `SIMCTL_CHILD_MY_FLAG=1 xcrun simctl launch ...`) that seed data and deep-link to a
   screen. These compile out of release; remove them after, or keep them clearly gated.
5. If a slot rejects your size, you're in the wrong slot — or resize an existing capture to
   the exact pixels with `scripts/resize-screenshots.sh` (a ~0.4% rescale between the
   ~19.5:9 sizes is visually imperceptible and dimensionally accepted).

Seed realistic data (rows spread over time) so charts/lists look full. Reset any test DB to
its clean fixture afterward if integration tests assert on row counts.

### 5. Store metadata (`/metadata`)

Produce a `APP_STORE_METADATA.md` the human pastes into ASC: app name (≤30, globally
unique), subtitle (≤30), promotional text (≤170, editable without review), description,
keywords (≤100, comma-separated, no spaces), support/marketing/privacy URLs, copyright,
primary category, age rating answers, and **App Review notes**. Choose a keyword-rich,
unique app name — a bare generic word is usually taken.

### 6. Support + privacy pages (`/support-site`)

Apple requires a live **Support URL** and **Privacy Policy URL**. Host two static pages
(`index.html` + `privacy.html`) on GitHub Pages. **Pages needs a public repo on the free
plan**, so if the app's code repo is private, put the pages in a small separate **public**
repo (e.g. `myapp-support`) and enable Pages (`gh api -X POST repos/<owner>/<repo>/pages -f
"source[branch]=main" -f "source[path]=/"`). URL: `https://<owner>.github.io/<repo>/`.

### 7. App Review demo access (critical for "bring your own backend" apps)

If the app needs a server/account/database to be usable, the reviewer needs a way in or
they reject as "unable to review." Best option: build a **built-in demo mode** (in-memory
sample data behind your service protocol) with a "Try the Demo" entry, and tell the
reviewer to use it in the review notes — no external server to keep alive. Otherwise
provide a working demo account / reachable read-only endpoint in the review notes.

### 8. Archive → export → upload (`/upload`)

Recipe (no-entitlements case; see §3 to add the embed step):

```sh
# 1) Unsigned release archive for device
xcodebuild archive -project <P>.xcodeproj -scheme <S> -configuration Release \
  -destination 'generic/platform=iOS' -archivePath /tmp/<App>.xcarchive \
  CODE_SIGNING_ALLOWED=NO

# 2) Export + upload with the ASC API key (auto-creates the distribution cert/profile)
xcodebuild -exportArchive -archivePath /tmp/<App>.xcarchive \
  -exportPath /tmp/<App>-export -exportOptionsPlist exportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath <p8> -authenticationKeyID <KEYID> -authenticationKeyIssuerID <ISSUER>
```

`exportOptions.plist` (template in `templates/`): `method=app-store-connect`,
`destination=upload`, `teamID=<TEAM>`, `signingStyle=automatic`, `uploadSymbols=true`.

Notes:
- The app **record must already exist** in ASC for the upload to associate (see top).
- Upload needs network + the signing keychain; the first run may show a one-time macOS
  keychain prompt — the **human** must approve it (login password → Always Allow). You
  cannot type it for them.
- On success you'll see `Upload succeeded` / `** EXPORT SUCCEEDED **`. The build then
  *processes* for ~5 min–1 h before it's selectable on the version page / TestFlight.
- Re-uploading: bump `CURRENT_PROJECT_VERSION` and repeat.

### 9. Submit (hand off to the human)

On the version page: paste metadata, drag in screenshots (one iPhone slot is enough),
select the build, complete **App Privacy** + **age rating**, paste **review notes**, choose
automatic/manual release, then **Add for Review → Submit**.

## Gotchas seen in the wild

- **iPad + portrait-only** fails validation unless `INFOPLIST_KEY_UIRequiresFullScreen = YES`
  (or you support all orientations).
- **Unsigned archive strips entitlements** → build rejected for a missing capability key.
  Embed entitlements on the archived app before export (§3).
- **Bundle ID is permanent** once the app record exists. Renaming means: register the new
  App ID, then delete + recreate the app record (if no build was uploaded yet).
- **Screenshot "wrong dimensions"** almost always means the image went into the wrong size
  slot, not that it's malformed.
- **XcodeGen has no `resources:` target key** — asset catalogs / `.xcprivacy` must live
  under `sources:` or they won't be bundled.
- **Generic app names** are usually taken; ASC enforces global uniqueness.
- **GitHub Pages won't run on a private repo** (free plan) — use a separate public repo.
- Keep secrets out of the repo and out of chat: `.p8` keys, passwords, private keys.

## Suggested order of operations

`/preflight` → `/privacy-manifest` → (human registers App ID + creates app record) →
`/metadata` → `/support-site` → `/screenshots` → `/upload` → human submits.
