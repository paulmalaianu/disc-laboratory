#!/bin/zsh
# Makes a copy of Disc Laboratory that uses your own LAME library.
# The original app is not changed.
# Usage: zsh replace-lame.sh "/Applications/Disc Laboratory.app" libmp3lame.0.dylib "$HOME/Applications/Disc Laboratory (my LAME).app"
set -euo pipefail
[[ $# == 3 ]] || { sed -n '2,4p' "$0"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$1"; LIB="$2"; COPY="$3"
[[ -f "$APP/Contents/Frameworks/libmp3lame.0.dylib" ]] || { echo "This is not Disc Laboratory: $APP"; exit 1; }
[[ -f "$LIB" ]] || { echo "Library not found: $LIB"; exit 1; }
[[ ! -e "$COPY" ]] || { echo "Already exists, choose another name: $COPY"; exit 1; }
# Keep the sandbox only if the original app has it.
SIGN=()
if codesign -d --entitlements - --xml "$APP" 2>/dev/null | grep -q com.apple.security.app-sandbox; then
  SIGN=(--entitlements "$HERE/entitlements.plist")
fi
mkdir -p "$(dirname "$COPY")"
cp -R "$APP" "$COPY"
cp "$LIB" "$COPY/Contents/Frameworks/libmp3lame.0.dylib"
install_name_tool -id @rpath/libmp3lame.0.dylib "$COPY/Contents/Frameworks/libmp3lame.0.dylib" 2>/dev/null
codesign --force --sign - "$COPY/Contents/Frameworks/libmp3lame.0.dylib"
codesign --force --sign - $SIGN "$COPY"
codesign --verify --deep --strict "$COPY"
echo "Done: $COPY"
