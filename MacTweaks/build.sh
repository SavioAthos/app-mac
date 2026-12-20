#!/bin/zsh
# Compila MacTweaks e crea MacTweaks.app (richiede i Command Line Tools: xcode-select --install)
set -e
cd "$(dirname "$0")"
swiftc -parse-as-library -O -o MacTweaks MacTweaks.swift
APP="MacTweaks.app"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
mv MacTweaks "$APP/Contents/MacOS/MacTweaks"
cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>MacTweaks</string>
<key>CFBundleIdentifier</key><string>com.savio.mactweaks</string>
<key>CFBundleExecutable</key><string>MacTweaks</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>1.2</string>
<key>CFBundleVersion</key><string>4</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PL
if [ -f Icon.png ]; then
  I=AppIcon.iconset; rm -rf $I; mkdir $I
  for s in 16 32 128 256 512; do
    sips -z $s $s Icon.png --out $I/icon_${s}x${s}.png >/dev/null
    sips -z $((s*2)) $((s*2)) Icon.png --out $I/icon_${s}x${s}@2x.png >/dev/null
  done
  iconutil -c icns $I -o "$APP/Contents/Resources/AppIcon.icns"; rm -rf $I
fi
codesign --force --deep --sign - "$APP"
echo "Fatto: $APP"
