#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Force Paste.app"
BIN_NAME="ForcePaste"

rm -rf "$APP_NAME"
mkdir -p "$APP_NAME/Contents/MacOS" "$APP_NAME/Contents/Resources"

# Compile an arm64-only Apple Silicon binary (requires Xcode Command Line Tools)
swiftc -O -target arm64-apple-macosx13.0 ForcePaste.swift -o "$APP_NAME/Contents/MacOS/$BIN_NAME"

if [ -f "icon.icns" ]; then
  cp icon.icns "$APP_NAME/Contents/Resources/AppIcon.icns"
fi

cat > "$APP_NAME/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>ForcePaste</string>
    <key>CFBundleIdentifier</key>
    <string>me.dae.force-paste.native</string>
    <key>CFBundleName</key>
    <string>Force Paste</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>2.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_NAME"

echo "Built native Apple Silicon app:"
lipo -archs "$APP_NAME/Contents/MacOS/$BIN_NAME"