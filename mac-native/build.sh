#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

app=build/USB-Phrases.app

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

clang++ -std=c++20 -O2 \
  -arch arm64 -arch x86_64 \
  -mmacosx-version-min=13.0 \
  -fobjc-arc -framework AppKit \
  launcher.mm \
  -o "$app/Contents/MacOS/USB-Phrases"

cp payload/* "$app/Contents/Resources/"
cp ../USB-Phrases.icns "$app/Contents/Resources/"
cp Info.plist "$app/Contents/Info.plist"

codesign --force --sign - "$app/Contents/Resources/librbmods.dylib"
codesign --force --sign - "$app"
codesign --verify --strict "$app"

lipo "$app/Contents/MacOS/USB-Phrases" -verify_arch arm64 x86_64
lipo "$app/Contents/Resources/librbmods.dylib" -verify_arch arm64 x86_64

cd build

rm -f USB-Phrases-Mac-Native.zip

zip -r -y USB-Phrases-Mac-Native.zip USB-Phrases.app

unzip -t USB-Phrases-Mac-Native.zip
