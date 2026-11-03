#!/usr/bin/env bash
# Re-render the LCARS wallpaper SVG into the PNG used by sway/swaylock.
# Install the Antonio font first (see install.sh) for authentic LCARS type.
set -eu
dir="$(cd "$(dirname "$0")/.." && pwd)"
svg="$dir/.images/wallpaper-lcars.svg"
png="$dir/.images/wallpaper-lcars.png"

if command -v inkscape >/dev/null; then
    inkscape "$svg" --export-type=png --export-filename="$png" -w 2560 -h 1440
elif command -v rsvg-convert >/dev/null; then
    rsvg-convert -w 2560 -h 1440 -o "$png" "$svg"
elif command -v convert >/dev/null; then
    convert -background black "$svg" -resize 2560x1440 "$png"
else
    echo "need inkscape, rsvg-convert or imagemagick" >&2
    exit 1
fi

# apply immediately on a running sway session
swaymsg "output * bg $png stretch" 2>/dev/null || true
echo "wrote $png"
