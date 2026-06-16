---
description: Archive, export, and upload a build to App Store Connect using an API key.
argument-hint: "[scheme] [.p8 path] [key id] [issuer id]"
allowed-tools: Bash, Read, Write, Glob
---

Archive and upload a build to App Store Connect. Scheme: $1. API key: $2 (Key ID $3,
Issuer $4).

Load the `app-store-release` skill (§3, §8). Confirm with the user before uploading
(it's outward-facing). Then:

1. Pre-checks: the app record must already exist in App Store Connect for this bundle id;
   `CURRENT_PROJECT_VERSION` must be higher than any prior upload for this version.
2. Ensure an `exportOptions.plist` exists (copy `${CLAUDE_PLUGIN_ROOT}/templates/exportOptions.plist`
   and set `teamID`). 
3. Run the recipe via `${CLAUDE_PLUGIN_ROOT}/scripts/upload.sh`:
   ```
   ${CLAUDE_PLUGIN_ROOT}/scripts/upload.sh \
     --scheme "$1" --project <P>.xcodeproj \
     --key "$2" --key-id "$3" --issuer "$4" \
     --export-options exportOptions.plist \
     [--entitlements path/to/App.entitlements]   # only if the app has capabilities
   ```
   - Without `--entitlements`: plain unsigned archive → export/upload.
   - With `--entitlements`: archive unsigned, codesign-embed the entitlements on the
     archived `.app`, then export/upload (preserves the capability keys).
4. The export/upload step needs network + the signing keychain and may trigger a **one-time
   macOS keychain prompt the user must approve themselves** (login password → Always Allow).
   Tell them if it appears; never type it for them. Use the sandbox-disabled bash for the
   actual upload (network access).
5. On `Upload succeeded` / `** EXPORT SUCCEEDED **`, tell the user the build will *process*
   for ~5 min–1 h before it's selectable on the version page / TestFlight.

Never print the contents of the `.p8` key. To re-upload, bump `CURRENT_PROJECT_VERSION` and
rerun.
