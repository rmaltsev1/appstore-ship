---
description: Draft App Store listing metadata (name, subtitle, description, keywords, review notes).
argument-hint: "[app name] [one-line pitch]"
allowed-tools: Read, Write, Grep, Glob
---

Draft `APP_STORE_METADATA.md` for this app. App name idea: $1. Pitch: $2.

First read the repo (README, feature code, any existing metadata) to ground the copy in
what the app actually does. Then produce a paste-ready file with:

- **App name** (≤30 chars, globally unique — propose a keyword-rich, likely-available name;
  warn if $1 looks generic/taken)
- **Subtitle** (≤30)
- **Promotional text** (≤170; editable later without review)
- **Description** (benefit-led; group features under short ALL-CAPS headers)
- **Keywords** (≤100 total, comma-separated, **no spaces**, no repeats of the name)
- **Primary category** (+ optional secondary)
- **Support URL**, **Marketing URL**, **Privacy Policy URL** (use the `/support-site` URLs
  if known)
- **Copyright** (`<year> <name>`)
- **Age rating** guidance (answers → rating)
- **App Privacy** answer (collected data types, or "no data collected")
- **Export compliance** note (`ITSAppUsesNonExemptEncryption` value and why)
- **App Review notes** — how the reviewer signs in / uses a demo; if the app has a built-in
  demo mode, tell them to use it (no external account needed)
- **What's New** text for this version

Keep it accurate to the code — don't invent features. Save as `APP_STORE_METADATA.md`.
