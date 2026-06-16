# App Store Ship — a Claude Code plugin

Ship native **iOS / iPadOS / macOS** apps to the App Store from the command line, with
Claude doing the heavy lifting. It captures a full, battle-tested release pipeline —
pre-flight project audit, privacy manifest, simulator screenshots at the right sizes, store
metadata, support/privacy pages, and the archive → export → **upload** recipe using an App
Store Connect API key — plus the gotchas that usually cost you a rejected build.

> Works great with Swift/SwiftUI projects, including XcodeGen-based ones.

## Install

```text
/plugin marketplace add rmaltsev1/appstore-ship
/plugin install appstore-ship@appstore-ship
```

(Or point at a local clone: `/plugin marketplace add ./appstore-ship`.)

## What you get

A model-invocable **skill** (`app-store-release`) — Claude automatically pulls in the full
playbook whenever you talk about releasing/submitting an app — and six slash commands for
the discrete phases:

| Command | What it does |
| :-- | :-- |
| `/preflight [proj] [bundleid] [team]` | Audit & fix Xcode release settings: signing, versions, encryption flag, device family, icon, privacy manifest. |
| `/privacy-manifest [src]` | Generate `PrivacyInfo.xcprivacy` from the app's actual required-reason API usage. |
| `/screenshots [scheme] [6.9\|6.5\|ipad13]` | Capture simulator screenshots at exact App Store sizes, clean 9:41 status bar, deterministic tap-free capture. |
| `/metadata [name] [pitch]` | Draft a paste-ready `APP_STORE_METADATA.md` (name, subtitle, description, keywords, review notes…). |
| `/support-site [name] [email]` | Generate + deploy Support and Privacy pages to GitHub Pages. |
| `/upload [scheme] [.p8] [keyid] [issuer]` | Archive (unsigned), optionally embed entitlements, then export + upload to App Store Connect. |
| `/submit-checklist [metadata.md]` | Print the final App Store Connect submission checklist, filled from your `APP_STORE_METADATA.md`. |

Plus reusable `scripts/` (`upload.sh`, `clean-statusbar.sh`, `resize-screenshots.sh`) and
`templates/` (`PrivacyInfo.xcprivacy`, `exportOptions.plist`).

## What only you can do (Claude can't)

The App Store Connect API can't create app records, and a bundle ID is permanent once an
app record exists. So you'll still, in the Apple sites: register the App ID, create the app
record, and do the final submission form. Everything else — including the build upload —
the plugin handles. The skill hands you a precise checklist for the manual web steps.

## Prerequisites

- Apple Developer Program membership + your **Team ID**.
- An **App Store Connect API key** (`.p8` + Key ID + Issuer ID) for CLI upload. Keep it
  secret; never commit it.
- macOS with Xcode, `xcrun simctl`, `xcodebuild`, `sips`, and (for support pages) `gh`.

## Typical flow

```text
/preflight  →  /privacy-manifest  →  (register App ID + create app record on Apple's sites)
→  /metadata  →  /support-site  →  /screenshots  →  /upload  →  submit in App Store Connect
```

## License

MIT — see [LICENSE](LICENSE).

---

Built from a real end-to-end App Store release. Issues & PRs welcome.
