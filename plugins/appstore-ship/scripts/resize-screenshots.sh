#!/usr/bin/env bash
# Copy a folder of PNG screenshots and resize each to exact App Store dimensions.
# Useful to derive a second size slot (e.g. 6.5") from a captured set (e.g. 6.9").
# The ~0.4% aspect difference between the modern ~19.5:9 iPhone sizes is imperceptible
# and the exact pixel dimensions are what App Store Connect validates.
#
# Usage: resize-screenshots.sh <src-dir> <dst-dir> <width> <height>
#   e.g. resize-screenshots.sh screenshots/6.9 screenshots/6.5 1284 2778
set -euo pipefail
SRC="${1:?src dir}" DST="${2:?dst dir}" W="${3:?width}" H="${4:?height}"

mkdir -p "$DST"
shopt -s nullglob
count=0
for f in "$SRC"/*.png "$SRC"/*.PNG; do
  base="$(basename "$f")"
  cp "$f" "$DST/$base"
  # sips -z takes HEIGHT then WIDTH; forces exact dimensions.
  sips -s format png -z "$H" "$W" "$DST/$base" >/dev/null
  echo "  $base -> ${W}x${H}"
  count=$((count+1))
done
echo "Resized $count file(s) into $DST (${W}x${H})."
