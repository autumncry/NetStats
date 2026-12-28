# Release Checklist

Use this checklist before publishing a new NetStats release.

## Build

- [ ] Update `CHANGELOG.md`.
- [ ] Update `docs/release-notes/vX.YZ.md`.
- [ ] Run `swift build -c release`.
- [ ] Set `NETSTATS_CODESIGN_IDENTITY` and a separate `NETSTATS_BUILD_DIR`, then run `NETSTATS_UNIVERSAL=1 scripts/package_app.sh release`.
- [ ] Submit the app to Apple for notarization and export the app with its ticket stapled.
- [ ] Point `NETSTATS_BUILD_DIR` at the notarized export and run `scripts/package_zip.sh`, followed by `scripts/make_appcast.sh`.
- [ ] Confirm the ZIP, its SHA-256 file and signed appcast are in the same output directory.

## Install Verification

- [ ] Extract the ZIP and confirm `NetStats.app` can be copied to `/Applications`.
- [ ] Launch NetStats manually on macOS.
- [ ] Confirm the menu bar item appears.
- [ ] Confirm the detail panel opens.
- [ ] Confirm public IP copy still works.
- [ ] Check the extracted app with `codesign`, `spctl` and `xcrun stapler validate`.

## Homebrew Tap

- [ ] Update `autumncry/homebrew-tap` cask version.
- [ ] Update the cask `sha256`.
- [ ] Run `brew style --cask autumncry/tap/netstats`.
- [ ] Run `brew fetch --cask autumncry/tap/netstats`.
- [ ] Run `brew install --cask --dry-run autumncry/tap/netstats`.

## GitHub

- [ ] Create or update the GitHub Release.
- [ ] Upload the ZIP asset.
- [ ] Upload the `.sha256` asset.
- [ ] Follow the [signed-update guide](software-updates.md) to verify the downloaded release ZIP and publish its signed appcast.
- [ ] Use the release notes file as the release body.
- [ ] Confirm GitHub Pages still deploys successfully.
- [ ] Confirm CI passes on `main`.
- [ ] Confirm README badges render correctly.

## Promotion

- [ ] Update `docs/launch-kit.md` if install commands or screenshots changed.
- [ ] Share the website link first: `https://netstats.ronnycao.com/`.
- [ ] Mention Homebrew and ZIP install options.
- [ ] Ask for feedback first, then mention starring as a lightweight close.
