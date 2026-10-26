#!/usr/bin/env bash
set -euo pipefail

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
dst="$here/logo-mark-v2-ornament.png"

candidates=(
  "${1:-}"
  "$HOME/Projects/Ryoku-on-NixOS/ryoku/assets/brand/logo-mark-v2.png"
  "$HOME/.local/share/ryoku/assets/brand/logo-mark-v2.png"
  "/usr/share/ryoku/assets/brand/logo-mark-v2.png"
)

src=""
for candidate in "${candidates[@]}"; do
  if [[ -n "$candidate" && -s "$candidate" ]]; then
    src="$candidate"
    break
  fi
done

if [[ -z "$src" ]]; then
  printf 'Could not find logo-mark-v2.png. Pass its path as argument 1.\n' >&2
  exit 1
fi

command -v ffmpeg >/dev/null 2>&1 || {
  printf 'ffmpeg is required once to bake the shipped silver Ryoku mark.\n' >&2
  exit 1
}

ffmpeg -hide_banner -loglevel error -y \
  -i "$src" \
  -filter_complex '[0:v]format=rgba,hue=s=0,eq=contrast=1.10:brightness=0.03[silver];[0:v]format=rgba,colorchannelmixer=aa=0.20[color];[silver][color]overlay=0:0:format=auto' \
  "$dst"

printf 'Wrote %s\n' "$dst"
