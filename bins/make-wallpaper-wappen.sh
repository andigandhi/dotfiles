#!/usr/bin/env bash
# Build the LCARS-flavoured coat-of-arms wallpaper:
#   - wappen.svg rendered on white, then recoloured:
#       white areas  -> black (merge into the background)
#       black lines  -> LCARS neon-carrot (#FF9933), anti-aliased
#   - centred, smaller than the old banner, on a 2560x1440 black canvas.
# Tune size with WAPPEN_W=<px>, colour with WAPPEN_C=#RRGGBB.
set -eu
dir="$(cd "$(dirname "$0")/.." && pwd)"
src="$dir/.images/wappen.svg"
png="$dir/.images/wallpaper-lcars-wappen.png"
W="${WAPPEN_W:-320}"
COLOR="${WAPPEN_C:-#FF9933}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

inkscape "$src" -b white --export-type=png --export-filename="$tmp/wappen_white.png" \
    -w "$((W * 2))"   # 2x supersampling -> crisp lines

python3 - "$tmp/wappen_white.png" "$png" "$W" "$COLOR" <<'EOF'
import sys
from PIL import Image, ImageChops

src, dst, w, color = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
rgb = tuple(int(color.lstrip('#')[i:i+2], 16) for i in (0, 2, 4))

im = Image.open(src).convert('L')
cov = im.point(lambda v: 255 - v)                       # black ink -> coverage
cov = cov.resize((w, max(1, round(cov.height * w / cov.width))), Image.LANCZOS)
ink = ImageChops.multiply(cov.convert('RGB'), Image.new('RGB', cov.size, rgb))

canvas = Image.new('RGB', (2560, 1440), (0, 0, 0))
canvas.paste(ink, ((2560 - ink.width) // 2, (1440 - ink.height) // 2))
canvas.save(dst)
EOF

swaymsg "output * bg $png stretch" 2>/dev/null || true
echo "wrote $png (wappen ${W}px, colour $COLOR)"
