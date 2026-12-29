#!/bin/sh
# Builds the Android app for other people: dist/solo-quest.apk
# Phones that have the first version (signed with the debug key) can update to
# it: the lineage file proves that the new key replaces the old one.
set -eu
cd "$(dirname "$0")/.."
K="${SOLOQUEST_KEY:-$HOME/SoloQuest-signing-key}"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
SIGN="$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)/apksigner"
[ -f "$K/release.jks" ] || { echo "Signing key not found in $K"; exit 1; }
[ -f config/google.json ] || { echo "config/google.json is missing (docs/SETUP.md)"; exit 1; }
# The build folder's path ends up inside the app, so it must not contain a name.
B="${BUILD_DIR:-/Users/Shared/SoloQuest-build}"
mkdir -p -m 700 "$B"
rsync -a --delete --exclude /build --exclude /.dart_tool --exclude /android/.gradle --exclude /android/.kotlin \
  --exclude /ios --exclude /docs --exclude /dist --exclude /public --exclude /firebase ./ "$B/"
# Phones only: code for computer processors would add 26 MB.
(cd "$B" && flutter build apk --release --target-platform android-arm,android-arm64 --dart-define-from-file=config/google.json)
mkdir -p dist
"$SIGN" sign --rotation-min-sdk-version 28 --lineage "$K/lineage" --out dist/solo-quest.apk \
  --ks "$K/first.keystore" --ks-pass pass:android \
  --next-signer --ks "$K/release.jks" --ks-pass file:"$K/password.txt" \
  "$B"/build/app/outputs/flutter-apk/app-release.apk
rm -f dist/solo-quest.apk.idsig
"$SIGN" verify --print-certs dist/solo-quest.apk
if unzip -p dist/solo-quest.apk 'lib/*/libapp.so' | grep -aq "$(id -un)"; then echo "Your user name is inside the app. Do not publish it."; exit 1; fi
