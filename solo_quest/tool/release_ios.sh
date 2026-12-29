#!/bin/sh
# Builds dist/solo-quest.ipa, unsigned. Each person signs it with their own
# Apple account in a tool such as Sideloadly or AltStore; Apple offers no other
# free way to hand out an iPhone app.
set -eu
cd "$(dirname "$0")/.."
OUT="$PWD/dist"
[ -f config/google.json ] || { echo "config/google.json is missing (docs/SETUP.md)"; exit 1; }
# The build folder's path ends up inside the app, so it must not contain a name.
B="${BUILD_DIR:-/Users/Shared/SoloQuest-build-ios}"
mkdir -p -m 700 "$B"
rsync -a --delete --exclude /build --exclude /.dart_tool --exclude /ios/Pods --exclude /ios/.symlinks --exclude /ios/Flutter/ephemeral \
  --exclude /android --exclude /docs --exclude /dist --exclude /public --exclude /firebase ./ "$B/"
cd "$B"
flutter build ios --release --no-codesign --dart-define-from-file=config/google.json
rm -rf build/ipa
mkdir -p build/ipa/Payload "$OUT"
cp -R build/ios/iphoneos/Runner.app build/ipa/Payload/
# Debug entries list files on this Mac. The app does not need them.
find build/ipa/Payload -type f | while read -r f; do
  if file -b "$f" | grep -q Mach-O; then xcrun strip -S "$f" 2>/dev/null; fi
done
if grep -rq "$(id -un)" build/ipa/Payload; then echo "Your user name is inside the app. Do not publish it."; exit 1; fi
rm -f "$OUT/solo-quest.ipa"
(cd build/ipa && zip -qry "$OUT/solo-quest.ipa" Payload)
