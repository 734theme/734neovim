#!/usr/bin/env bash
# regenerates images/734-dark.png, images/734-light.png and images/hero.png
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
images=$here/../../images
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

find_chrome() {
	for bin in chromium google-chrome chrome \
		"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
		"/Applications/Chromium.app/Contents/MacOS/Chromium"; do
		if command -v "$bin" >/dev/null 2>&1 || [[ -x "$bin" ]]; then
			echo "$bin"
			return
		fi
	done
	echo "chromium / Google Chrome not found" >&2
	exit 1
}

CHROME=$(find_chrome)

"$here/capture.sh" dark "$tmp/dark.ansi"
"$here/capture.sh" light "$tmp/light.ansi"

shoot() { # <html> <png> <size from render.py>
	local w=${3% *} h=${3#* }
	"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
		--default-background-color=00000000 --window-size="$w,$h" \
		--screenshot="$2" "file://$1" 2>/dev/null
	if command -v magick >/dev/null 2>&1; then
		magick "$2" -strip -define png:compression-level=9 "$2"
	else
		python3 -c 'from PIL import Image; import sys; p=sys.argv[1]; Image.open(p).save(p, optimize=True)' "$2" 2>/dev/null || true
	fi
}

shoot "$tmp/dark.html" "$images/734-dark.png" \
	"$("$here/render.py" "$tmp/dark.html" "palette.ts — colorscheme 734" "$tmp/dark.ansi")"
shoot "$tmp/light.html" "$images/734-light.png" \
	"$("$here/render.py" "$tmp/light.html" "palette.ts — colorscheme 734-light" "$tmp/light.ansi")"
shoot "$tmp/hero.html" "$images/hero.png" \
	"$("$here/render.py" "$tmp/hero.html" "palette.ts — 734 / 734-light" "$tmp/dark.ansi" "$tmp/light.ansi")"
ls -l "$images"/734-dark.png "$images"/734-light.png "$images"/hero.png
