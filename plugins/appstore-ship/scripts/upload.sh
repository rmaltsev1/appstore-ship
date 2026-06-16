#!/usr/bin/env bash
# Archive an iOS app unsigned, (optionally) embed entitlements, then export + upload to
# App Store Connect using an API key. Reusable across projects.
#
# Usage:
#   upload.sh --scheme MyApp --project MyApp.xcodeproj \
#             --key /path/AuthKey_XXXX.p8 --key-id XXXX --issuer <issuer-uuid> \
#             --export-options exportOptions.plist \
#             [--workspace MyApp.xcworkspace] \
#             [--configuration Release] \
#             [--archive-path /tmp/MyApp.xcarchive] \
#             [--entitlements path/to/App.entitlements]
#
# Notes:
# - The app record must already exist in App Store Connect for the bundle id.
# - Bump CURRENT_PROJECT_VERSION before re-uploading (Apple rejects duplicate builds).
# - Never commit or print the .p8 key.
set -euo pipefail

SCHEME="" PROJECT="" WORKSPACE="" CONFIG="Release"
ARCHIVE="/tmp/asc-upload.xcarchive" EXPORT_OPTS="" KEY="" KEY_ID="" ISSUER="" ENTITLEMENTS=""

while [ $# -gt 0 ]; do
  case "$1" in
    --scheme) SCHEME="$2"; shift 2;;
    --project) PROJECT="$2"; shift 2;;
    --workspace) WORKSPACE="$2"; shift 2;;
    --configuration) CONFIG="$2"; shift 2;;
    --archive-path) ARCHIVE="$2"; shift 2;;
    --export-options) EXPORT_OPTS="$2"; shift 2;;
    --key) KEY="$2"; shift 2;;
    --key-id) KEY_ID="$2"; shift 2;;
    --issuer) ISSUER="$2"; shift 2;;
    --entitlements) ENTITLEMENTS="$2"; shift 2;;
    *) echo "Unknown arg: $1" >&2; exit 2;;
  esac
done

for v in SCHEME EXPORT_OPTS KEY KEY_ID ISSUER; do
  if [ -z "${!v}" ]; then echo "Missing required --${v,,}" >&2; exit 2; fi
done
if [ -z "$PROJECT" ] && [ -z "$WORKSPACE" ]; then
  echo "Provide --project or --workspace" >&2; exit 2
fi

CONTAINER=()
[ -n "$PROJECT" ] && CONTAINER=(-project "$PROJECT")
[ -n "$WORKSPACE" ] && CONTAINER=(-workspace "$WORKSPACE")

echo "==> Archiving (unsigned) $SCHEME [$CONFIG] for generic/iOS"
rm -rf "$ARCHIVE"
xcodebuild archive "${CONTAINER[@]}" -scheme "$SCHEME" -configuration "$CONFIG" \
  -destination 'generic/platform=iOS' -archivePath "$ARCHIVE" \
  CODE_SIGNING_ALLOWED=NO

APP=$(/usr/bin/find "$ARCHIVE/Products/Applications" -maxdepth 1 -name '*.app' | head -1)
if [ -z "$APP" ]; then echo "No .app in archive" >&2; exit 1; fi
echo "==> Archived: $APP"

if [ -n "$ENTITLEMENTS" ]; then
  echo "==> Embedding entitlements (ad-hoc) before export"
  codesign -f -s - --entitlements "$ENTITLEMENTS" --generate-entitlement-der "$APP"
  echo "--- entitlements now on the app: ---"
  codesign -d --entitlements :- "$APP" 2>/dev/null || true
fi

EXPORT_DIR="${ARCHIVE%.xcarchive}-export"
rm -rf "$EXPORT_DIR"
echo "==> Exporting + uploading to App Store Connect"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$EXPORT_DIR" \
  -exportOptionsPlist "$EXPORT_OPTS" \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER"

echo "==> Done. If you saw 'Upload succeeded' / '** EXPORT SUCCEEDED **', the build is now"
echo "    processing in App Store Connect (5 min - 1 h) before it's selectable / in TestFlight."
