#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

swift test
out="$PWD/.build/ios"
xcodebuild -quiet -project ExploreDAO/ExploreDAO.xcodeproj -target ExploreDAO \
    -configuration Debug -sdk iphonesimulator \
    SYMROOT="$out" OBJROOT="$out" CODE_SIGNING_ALLOWED=NO ONLY_ACTIVE_ARCH=NO build

app="$out/Debug-iphonesimulator/ExploreDAO.app"
test -x "$app/ExploreDAO"
plutil -lint "$app/PrivacyInfo.xcprivacy"
for artwork in mark harbor-roast clay-room night-garden; do
    test -s "$app/$artwork.png"
done
for permission in NFCReaderUsageDescription NSBluetoothAlwaysUsageDescription; do
    test -n "$(plutil -extract "$permission" raw "$app/Info.plist")"
done
echo "Simulator build, artwork and permission checks passed."
