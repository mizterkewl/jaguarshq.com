#!/bin/bash
# Builds "Jaguars Academy Elite Inc.app" (Apple silicon + Intel) and a zip for release.
# Run on a Mac with Xcode or the Command Line Tools: bash mac/build.sh
set -euo pipefail
cd "$(dirname "$0")"

NAME="Jaguars Academy Elite Inc"
APP="build/$NAME.app"
VER=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Info.plist)

rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset

for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos12.0" -o "build/JaguarsHub-$arch" Sources/main.swift
done
lipo -create -output "$APP/Contents/MacOS/JaguarsHub" build/JaguarsHub-arm64 build/JaguarsHub-x86_64
cp Info.plist "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

for s in 16 32 128 256 512; do
  sips -z $s $s icon.png --out "build/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z $d $d icon.png --out "build/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

# Ad-hoc signature. Swap "-" for a Developer ID once JAE's Apple Developer account is active.
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

ZIP="Jaguars-Academy-Elite-Inc-$VER.zip"
(cd build && ditto -c -k --sequesterRsrc --keepParent "$NAME.app" "$ZIP")
shasum -a 256 "build/$ZIP"
echo "Built build/$ZIP"
