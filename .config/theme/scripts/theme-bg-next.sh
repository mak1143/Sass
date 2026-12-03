#!/usr/bin/env bash
# Cycle to the next wallpaper for the current theme.
set -euo pipefail
ROOT="$HOME/.config/theme"
NAME=$(cat "$ROOT/current" 2>/dev/null || ls "$ROOT/themes" | head -1)
files=()
for d in "$ROOT/backgrounds/$NAME" "$ROOT/backgrounds/global"; do
  [[ -d "$d" ]] || continue
  while IFS= read -r f; do files+=("$f"); done < <(find "$d" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
done
((${#files[@]})) || files=("$ROOT/generated/$NAME.png")
current=$(cat "$ROOT/current-wallpaper" 2>/dev/null || true)
idx=-1
for i in "${!files[@]}"; do [[ ${files[$i]} == "$current" ]] && idx=$i && break; done
next=${files[$(((idx + 1) % ${#files[@]}))]}
exec "$ROOT/scripts/theme-set.sh" "$NAME" "$next"
