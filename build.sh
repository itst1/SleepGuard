#!/bin/sh
# SleepGuard をビルドして ~/Applications/SleepGuard.app に置く
# 使い方: ./build.sh [出力先フォルダ]  (省略時は ~/Applications)
set -e
cd "$(dirname "$0")"
APP="${1:-$HOME/Applications}/SleepGuard.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
TMP=$(mktemp -d)
swiftc -O -target arm64-apple-macos13.0  main.swift -o "$TMP/arm64"
swiftc -O -target x86_64-apple-macos13.0 main.swift -o "$TMP/x86_64"
lipo -create "$TMP/arm64" "$TMP/x86_64" -output "$APP/Contents/MacOS/SleepGuard"
rm -rf "$TMP"
cp sleepguard.sh "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>SleepGuard</string>
<key>CFBundleIdentifier</key><string>local.sleepguard</string>
<key>CFBundleExecutable</key><string>SleepGuard</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PL
codesign --force -s - "$APP"
echo "built $APP"
