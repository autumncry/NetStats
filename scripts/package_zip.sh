#!/usr/bin/env bash
# Package only the final, notarized export. Re-signing after this step breaks the ticket.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="${NETSTATS_BUILD_DIR:?Specify the directory containing the notarized export}/NetStats.app"
DIST="${NETSTATS_DIST_DIR:-$ROOT/dist}"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/Resources/Info.plist")"
ARCHIVE="NetStats-$VERSION.zip"
mkdir -p "$DIST"
TMP="$(mktemp -d "$DIST/.zip.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

for key in CFBundleIdentifier CFBundleShortVersionString CFBundleVersion; do
    [[ "$(/usr/libexec/PlistBuddy -c "Print :$key" "$APP/Contents/Info.plist")" == "$(/usr/libexec/PlistBuddy -c "Print :$key" "$ROOT/Resources/Info.plist")" ]]
done
ditto -c -k --sequesterRsrc --keepParent "$APP" "$TMP/$ARCHIVE"
ditto -x -k "$TMP/$ARCHIVE" "$TMP/check"
EXPORTED="$TMP/check/NetStats.app"
codesign --verify --strict --deep --all-architectures "$EXPORTED"
case "$(lipo -archs "$EXPORTED/Contents/MacOS/NetStats")" in
    "arm64 x86_64"|"x86_64 arm64") ;;
    *) echo "The release must include both arm64 and x86_64" >&2; exit 1 ;;
esac
xcrun stapler validate "$EXPORTED" >&2
spctl --assess --type execute -vv "$EXPORTED"
(cd "$TMP" && shasum -a 256 "$ARCHIVE" > "$ARCHIVE.sha256")
mv "$TMP/$ARCHIVE" "$TMP/$ARCHIVE.sha256" "$DIST/"
echo "$DIST/$ARCHIVE"
