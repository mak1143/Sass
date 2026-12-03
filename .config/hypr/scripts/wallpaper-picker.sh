#!/usr/bin/env bash
# Pick a wallpaper visually, then apply it + palette.
set -euo pipefail
DIR="$HOME/Pictures/wallpaper"
img=$(yad --file --title="Wallpaper" --filename="$DIR/" \
  --file-filter='Images | *.jpg *.jpeg *.png *.webp' \
  --width=960 --height=640) || exit 0
[[ -n "${img:-}" ]] || exit 0
exec "$HOME/.config/hypr/scripts/wallpaper-switch.sh" "$img"
