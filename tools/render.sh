#!/bin/bash
# Pakai (parameter lewat variabel lingkungan):
#   MODE=png SRC=design/screens/login.html OUT=design/png/login.png W=390 H=844 tools/render.sh
#   MODE=pdf SRC=promo/flyer-a5.html OUT=promo/out/flyer-a5.pdf tools/render.sh
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ -f "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe" ]]; then
  CHROME="/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"
elif [[ -f "C:/Program Files/Google/Chrome/Application/chrome.exe" ]]; then
  CHROME="C:/Program Files/Google/Chrome/Application/chrome.exe"
fi
IN="file://$(cd "$(dirname "$SRC")" && pwd)/$(basename "$SRC")"
mkdir -p "$(dirname "$OUT")"
if [[ "$MODE" == "png" ]]; then
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --window-size="${W:-390},${H:-844}" --screenshot="$OUT" "$IN"
else
  "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf="$OUT" "$IN"
fi
