#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Package locally built Concat (macOS arm64 Fork) into Concat.app and install to target path.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${1:-debug}"
TARGET_APP="${2:-/Applications/Concat.app}"
BIN="$REPO_ROOT/src/target/$PROFILE/concat"

if [ ! -x "$BIN" ]; then
  echo "error: built binary not found at $BIN" >&2
  exit 1
fi

VERSION="$(awk -F'"' '/^version =/{print $2; exit}' "$REPO_ROOT/src/Cargo.toml")"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
APP="$STAGE/Concat.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/concat"
chmod +x "$APP/Contents/MacOS/concat"

ICONSET="$STAGE/Concat.iconset"
mkdir -p "$ICONSET"
ICONS="$REPO_ROOT/assets/icons"
cp "$ICONS/concat_logo_16.png"  "$ICONSET/icon_16x16.png"
cp "$ICONS/concat_logo_32.png"  "$ICONSET/icon_16x16@2x.png"
cp "$ICONS/concat_logo_32.png"  "$ICONSET/icon_32x32.png"
cp "$ICONS/concat_logo_64.png"  "$ICONSET/icon_32x32@2x.png"
cp "$ICONS/concat_logo_128.png" "$ICONSET/icon_128x128.png"
cp "$ICONS/concat_logo_256.png" "$ICONSET/icon_128x128@2x.png"
cp "$ICONS/concat_logo_256.png" "$ICONSET/icon_256x256.png"
cp "$ICONS/concat_logo_512.png" "$ICONSET/icon_256x256@2x.png"
cp "$ICONS/concat_logo_512.png" "$ICONSET/icon_512x512.png"
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/Concat.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Concat</string>
  <key>CFBundleDisplayName</key><string>Concat</string>
  <key>CFBundleIdentifier</key><string>app.concat.editor</string>
  <key>CFBundleVersion</key><string>${VERSION}</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleExecutable</key><string>concat</string>
  <key>CFBundleIconFile</key><string>Concat</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSSupportsAutomaticGraphicsSwitching</key><true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
rm -rf "$TARGET_APP"
mkdir -p "$(dirname "$TARGET_APP")"
mv "$APP" "$TARGET_APP"
echo "Installed Concat ${VERSION} -> $TARGET_APP"
"$TARGET_APP/Contents/MacOS/concat" --version
