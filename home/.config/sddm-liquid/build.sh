#!/usr/bin/env bash
# Собирает тему в указанную папку: код из этой папки и фон из обоев (картинка в репозиторий не входит).
#   build.sh <папка-назначения> [обои]
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="${1:?укажи папку назначения}"
accent_file="$HOME/.cache/qs-lite/accent.json"
wall="${2:-$(jq -r '.image // empty' "$accent_file")}"
[[ -f "$wall" ]] || { echo "не найдены обои: $wall" >&2; exit 1; }

mkdir -p "$out"
cp "$src/Main.qml" "$src/metadata.desktop" "$out/"
magick "$wall" -resize '2560x2560^' -strip -quality 92 "$out/background.jpg"
magick "$out/background.jpg" -resize 25% -blur 0x9 -resize 400% -modulate 90,115 -strip -quality 90 "$out/blurred.jpg"

primary="$(jq -r '.primary // "#a8c3e6"' "$accent_file")"
accent="$(jq -r '.accent // "#306ec0"' "$accent_file")"
printf '[General]\naccent=%s\naccentStrong=%s\n' "$primary" "$accent" > "$out/theme.conf"
chmod -R a+rX "$out"
echo "тема собрана: $out"
