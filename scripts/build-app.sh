#!/bin/sh
# Builds build/Postgres Picker.app. Pass --install to copy it to /Applications.
set -eu
cd "$(dirname "$0")/.."

swift build -c release
app="build/Postgres Picker.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/PostgresPicker" "$app/Contents/MacOS/PostgresPicker"

rm -rf build/AppIcon.iconset
swift scripts/make-icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"

cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Postgres Picker</string>
    <key>CFBundleDisplayName</key><string>Postgres Picker</string>
    <key>CFBundleIdentifier</key><string>local.postgrespicker</string>
    <key>CFBundleExecutable</key><string>PostgresPicker</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$app"
echo "Built $app"

if [ "${1:-}" = "--install" ]; then
    rm -rf "/Applications/Postgres Picker.app"
    cp -R "$app" /Applications/
    echo "Installed /Applications/Postgres Picker.app"
fi
