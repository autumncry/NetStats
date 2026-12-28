#!/usr/bin/env bash
# Build a signed release candidate locally. Publish only after the final ZIP
# can be downloaded from its permanent GitHub Release URL.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
DIST="${NETSTATS_DIST_DIR:-$ROOT/dist}"
INFO="${NETSTATS_BUILD_DIR:-$ROOT/build}/NetStats.app/Contents/Info.plist"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$INFO")"
TAG="$(python3 -c 'import json; print(json.load(open("npm/package.json"))["githubReleaseTag"])')"
ARCHIVE="NetStats-$VERSION.zip"
# NetStats ships one universal artifact under this name. Never sign a host-only
# test build for this feed; Intel and Apple Silicon share the same update URL.
TMP="$(mktemp -d "$DIST/.appcast.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
(cd "$DIST" && shasum -a 256 -c "$ARCHIVE.sha256" >&2)
ln "$DIST/$ARCHIVE" "$TMP/$ARCHIVE"
ditto -x -k "$TMP/$ARCHIVE" "$TMP/check"
IMAGE_APP="$TMP/check/NetStats.app"
codesign --verify --strict --deep --all-architectures "$IMAGE_APP"
xcrun stapler validate "$IMAGE_APP" >&2
spctl --assess --type execute -vv "$IMAGE_APP"
cmp "$INFO" "$IMAGE_APP/Contents/Info.plist"
cmp "${INFO%/Info.plist}/MacOS/NetStats" "$IMAGE_APP/Contents/MacOS/NetStats"
case "$(lipo -archs "$IMAGE_APP/Contents/MacOS/NetStats")" in
    "arm64 x86_64"|"x86_64 arm64") ;;
    *) echo "The release must include both arm64 and x86_64" >&2; exit 1 ;;
esac
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$IMAGE_APP/Contents/Info.plist")" == com.ronnycao.netstats ]]
rm -rf "$TMP/check"
cp "$ROOT/docs/release-notes/$TAG.md" "$TMP/NetStats-$VERSION.md"

# These tools come from Sparkle's pinned, checksum-verified SwiftPM binary artifact.
TOOL="$ROOT/.build/universal/artifacts/sparkle/Sparkle/bin/generate_appcast"
[[ "$(shasum -a 256 "$TOOL" | cut -d' ' -f1)" == cdc53c1da293c5f89648929678df2072f72a9f18d91744a06fcb8cc0e12a3219 ]]
"$TOOL" --account NetStats --maximum-deltas 0 --embed-release-notes \
    --download-url-prefix "https://github.com/autumncry/netstats/releases/download/$TAG/" \
    --link "https://github.com/autumncry/netstats" \
    --full-release-notes-url "https://github.com/autumncry/netstats/releases/tag/$TAG" \
    -o "$TMP/appcast.xml" "$TMP" >&2
xcrun swift "$ROOT/scripts/verify_appcast.swift" "$INFO" "$TMP/appcast.xml" "$TAG" "$DIST/$ARCHIVE" >&2
mv "$TMP/appcast.xml" "$DIST/appcast.xml"
echo "$DIST/appcast.xml"
