#!/bin/bash
# Pakai: PLATFORM=ios|android|both tools/liveview.sh  (jalankan dari root project)
PLATFORM="${PLATFORM:-ios}"
OUT=.builder/artifacts/live
mkdir -p "$OUT"
while true; do
  if [[ "$PLATFORM" != "android" ]]; then
    xcrun simctl io booted screenshot --type=png "$OUT/ios.tmp.png" >/dev/null 2>&1 \
      && mv "$OUT/ios.tmp.png" "$OUT/ios.png"
  fi
  if [[ "$PLATFORM" != "ios" ]]; then
    adb exec-out screencap -p > "$OUT/android.tmp.png" 2>/dev/null \
      && [[ -s "$OUT/android.tmp.png" ]] && mv "$OUT/android.tmp.png" "$OUT/android.png"
  fi
  sleep 3
done
