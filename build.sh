#!/bin/bash
set -euo pipefail
root="$PWD"
mkdir -p out
cd out
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
version=4.7.2-stable
url=https://github.com/godotengine/godot/releases/download/$version
fetch() { curl -fsSL --retry 3 -o "$1" "$url/$1"; }
fetch SHA512-SUMS.txt
for part in macos.universal.zip export_templates.tpz; do
  file="Godot_v${version}_$part"
  fetch "$file"
  grep -F "$file" SHA512-SUMS.txt | shasum -a 512 -c -
done
ditto -x -k Godot*macos.universal.zip .
templates="$HOME/Library/Application Support/Godot/export_templates/4.7.2.stable"
mkdir -p "$templates"
unzip -jo Godot*tpz templates/ios.zip -d "$templates"
godot="$PWD/Godot.app/Contents/MacOS/Godot"
"$godot" --headless --path "$root/game" --import
"$godot" --headless --path "$root/game" --export-release iOS "$PWD/Orbit.ipa"
test -d Orbit.xcodeproj
xcodebuild -project Orbit.xcodeproj -scheme Orbit -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$PWD/DD" \
  ARCHS=arm64 CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" DEVELOPMENT_TEAM="" build
mkdir Payload
ditto DD/Build/Products/Release-iphoneos/Orbit.app Payload/Orbit.app
/usr/bin/zip -qry Orbit.ipa Payload
unzip -tq Orbit.ipa
unzip -q Orbit.ipa -d inspect
python3 "$root/verify.py" Orbit.ipa
app=inspect/Payload/Orbit.app
exe="$app/$(plutil -extract CFBundleExecutable raw "$app/Info.plist")"
test -x "$exe"
lipo "$exe" -verify_arch arm64
xcrun vtool -show-build "$exe" | tee platform.txt
grep -Eq 'platform +IOS[[:space:]]*$' platform.txt
if codesign -dv "$exe" 2>/dev/null; then echo 'Unexpected signature'; exit 1; fi
shasum -a 256 Orbit.ipa


