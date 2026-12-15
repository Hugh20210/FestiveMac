#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
NAME="Mac新装"
BIN="MacXinZhuang"
BUNDLE_ID="com.hugh.huaxia-seasons"
VERSION="3.6.0"
BUILD_DIR="$ROOT/build"
APP="$BUILD_DIR/$NAME.app"

mkdir -p "$BUILD_DIR"

echo "==> 编译"
swiftc -O -swift-version 5 "$ROOT"/Sources/*.swift -o "$BUILD_DIR/$BIN"

echo "==> 打包 $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BUILD_DIR/$BIN" "$APP/Contents/MacOS/$BIN"

# 四季与节日曲目由程序在用户本机首次播放时合成并缓存（见 MusicSynth.ensure），安装包只带圣诞的 5 首录音
mkdir -p "$APP/Contents/Resources/Music"
cp "$ROOT"/assets/music/*.mp3 "$APP/Contents/Resources/Music/"
cp "$ROOT/assets/screensaver_bg.jpg" "$APP/Contents/Resources/"
cp -R "$ROOT/licenses" "$APP/Contents/Resources/"

if [[ ! -f "$ROOT/assets/AppIcon.icns" ]]; then
  echo "==> 绘制图标"
  ICONS="$BUILD_DIR/AppIcon.iconset"
  rm -rf "$ICONS"; mkdir -p "$ICONS"
  "$BUILD_DIR/$BIN" --snapshot "$BUILD_DIR" 0 icon
  for s in 16 32 128 256 512; do
    sips -z $s $s "$BUILD_DIR/icon-0.png" --out "$ICONS/icon_${s}x${s}.png" >/dev/null
    sips -z $((s*2)) $((s*2)) "$BUILD_DIR/icon-0.png" --out "$ICONS/icon_${s}x${s}@2x.png" >/dev/null
  done
  iconutil -c icns "$ICONS" -o "$ROOT/assets/AppIcon.icns"
fi
cp "$ROOT/assets/AppIcon.icns" "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>$NAME</string>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key><string>$BIN</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>13</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

echo "==> 签名（本地 ad-hoc）"
codesign --force --deep --sign - "$APP" >/dev/null

if [[ "${1:-}" == "--install" ]]; then
  echo "==> 安装到 /Applications"
  rm -rf "/Applications/$NAME.app"
  # 旧名「华夏四季」：移到废纸篓（可从废纸篓恢复）
  if [[ -d "/Applications/华夏四季.app" ]]; then
    mv "/Applications/华夏四季.app" "$HOME/.Trash/华夏四季-旧版-$(date +%Y%m%d%H%M%S).app"
    echo "==> 旧版「华夏四季.app」已移到废纸篓"
  fi
  cp -R "$APP" "/Applications/$NAME.app"
  xattr -cr "/Applications/$NAME.app" 2>/dev/null || true
  echo "==> 已安装：/Applications/$NAME.app"
fi

echo "完成。运行：open \"$APP\""
