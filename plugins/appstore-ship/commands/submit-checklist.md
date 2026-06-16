---
description: Print the final App Store Connect submission checklist (the manual web steps).
argument-hint: "[path to APP_STORE_METADATA.md]"
allowed-tools: Read, Glob
---

Produce the final **App Store Connect submission checklist** — the steps only a human can
do in the web UI to get the build submitted for review.

First, if `APP_STORE_METADATA.md` exists (at $1 or in the repo), read it and **fill the
checklist with the real values** (app name, subtitle, keywords, URLs, copyright, category,
review notes). If it's missing, leave clearly-marked placeholders and suggest running
`/metadata`.

Also confirm prerequisites where you can: that a build was uploaded (mention it must finish
*processing* — 5 min to ~1 h — before it's selectable) and that screenshots exist under
`screenshots/`.

Output an ordered, checkbox checklist covering exactly these, in this order:

0. **Prerequisite** — build finished processing and shows under the app (TestFlight / the
   version page's Build section).
1. **App Information** — subtitle; primary category (+ optional secondary); content rights
   ("no third-party content" unless otherwise); age rating (answer the questionnaire → e.g. 4+).
2. **Pricing and Availability** — price (e.g. Free); territories.
3. **The version page** — promotional text, description, keywords; Support URL; Marketing
   URL (optional); **screenshots** (drag into one iPhone size slot — 6.9" or 6.5" — that's
   enough); **select the build**; copyright; **App Review Information** (paste the review
   notes; if there's a built-in demo, tell the reviewer to use it — no account needed).
4. **App Privacy** — data collection answer (e.g. "No, we do not collect data"); Privacy
   Policy URL.
5. **Export compliance** — should not prompt if `ITSAppUsesNonExemptEncryption = NO` is set;
   if it does, answer uses-encryption = Yes → exempt (standard TLS/SSH).
6. **Release option** — automatic on approval, or manual.
7. **Add for Review → Submit.**

End with the two most common foot-guns: you only need **one** iPhone screenshot size slot,
and the **bundle ID is permanent** once the app record exists. Keep it tight and skimmable.
