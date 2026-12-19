#!/usr/bin/env bash
# Shoot the demo from the app alone: deterministic states, headless Chrome, ffmpeg.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE/demo.mp4}"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
CHROME="${CHROME:-$(command -v google-chrome || command -v chromium || command -v chromium-browser)}"
[ -n "${CHROME:-}" ] || { echo "no chrome binary" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "no ffmpeg" >&2; exit 1; }
i=0
for step in setup run grade; do
  i=$((i+1)); frame=$(printf "%s/frame_%02d.png" "$WORK" "$i")
  "$CHROME" --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
    --window-size=1280,1000 --force-device-scale-factor=1 --virtual-time-budget=4000 \
    --screenshot="$frame" "file://$HERE/index.html?demo=$step" >/dev/null 2>&1
  [ -s "$frame" ] || { echo "frame $i ($step) did not render" >&2; exit 1; }
  echo "frame $i: $step"
done
ffmpeg -y -loglevel error -framerate 1/3.5 -i "$WORK/frame_%02d.png" \
  -vf "scale=1280:720:flags=lanczos,format=yuv420p" -r 30 -c:v libx264 -preset medium -crf 20 \
  -movflags +faststart "$OUT"
echo "wrote $OUT"
ffprobe -v error -show_entries format=duration,size -show_entries stream=width,height -of default=noprint_wrappers=1 "$OUT"
