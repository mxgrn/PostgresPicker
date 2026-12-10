#!/bin/sh
# Builds build/PGSwitch.app. Pass --install to copy it to /Applications.
set -eu
cd "$(dirname "$0")/.."

swift build -c release
app=build/PGSwitch.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/PGSwitch" "$app/Contents/MacOS/PGSwitch"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>PGSwitch</string>
    <key>CFBundleIdentifier</key><string>local.pgswitch</string>
    <key>CFBundleExecutable</key><string>PGSwitch</string>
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
    rm -rf /Applications/PGSwitch.app
    cp -R "$app" /Applications/
    echo "Installed /Applications/PGSwitch.app"
fi
