---
description: Generate and deploy Support + Privacy Policy pages on GitHub Pages.
argument-hint: "[app name] [support email]"
allowed-tools: Bash, Read, Write, Glob
---

Create and deploy a Support page and Privacy Policy page for: $1 (contact: $2).

App Store requires a live Support URL and Privacy Policy URL. Steps:

1. Generate `index.html` (support: short intro, getting-started, FAQ, contact email $2) and
   `privacy.html` (accurate policy — for a no-collection/no-backend app, state that
   plainly; reflect Keychain/local storage and any direct-to-server connections). Match the
   app's real behavior; date the privacy page today.
2. Host on **GitHub Pages**. Pages needs a **public** repo on the free plan, so:
   - If this app's repo is private, create a small separate public repo
     `<slug>-support` and put the two files at its root.
   - `gh repo create <owner>/<slug>-support --public --source=. --push`
   - Enable Pages from `main /`:
     `gh api -X POST repos/<owner>/<slug>-support/pages -f "source[branch]=main" -f "source[path]=/"`
3. Poll until live (`curl -s -o /dev/null -w '%{http_code}' <url>` returns 200) and print:
   - Support URL: `https://<owner>.github.io/<slug>-support/`
   - Privacy URL: `https://<owner>.github.io/<slug>-support/privacy.html`

Confirm with the user before creating a public repo or pushing. Also keep a source copy in
the app repo's `docs/` so the two stay in sync.
