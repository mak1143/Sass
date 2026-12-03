#!/usr/bin/env bash
# Set the wallpaper with awww and regenerate the wallust palette.
# Usage: wallpaper-switch.sh [next|restore|/path/to/image]
set -euo pipefail

DIR="$HOME/Pictures/wallpaper"
STATE="${XDG_CACHE_HOME:-$HOME/.cache}/wallust/current-wallpaper"
TRANSITION=(--transition-type any --transition-duration 1 --transition-fps 60)

pick_random() {
  local current="$1" candidate tries=0
  mapfile -t files < <(find "$DIR" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
  ((${#files[@]})) || { echo "no wallpapers in $DIR" >&2; exit 1; }
  while :; do
    candidate="${files[RANDOM % ${#files[@]}]}"
    [[ "$candidate" != "$current" || ${#files[@]} -eq 1 ]] && break
    ((++tries > 20)) && break
  done
  printf '%s\n' "$candidate"
}

start_daemon() {
  pgrep -x awww-daemon >/dev/null || {
    setsid awww-daemon >/dev/null 2>&1 < /dev/null &
    for _ in {1..50}; do
      pgrep -x awww-daemon >/dev/null && break
      sleep 0.1
    done
  }
}

case "${1:-next}" in
  next)
    current=""
    [[ -f "$STATE" ]] && current="$(cat "$STATE")"
    img="$(pick_random "$current")"
    ;;
  restore)
    img=""
    [[ -f "$STATE" ]] && img="$(cat "$STATE")"
    [[ -f "$img" ]] || img="$(pick_random "")"
    ;;
  *)
    img="$1"
    ;;
esac

[[ -f "$img" ]] || { echo "not an image: $img" >&2; exit 1; }

start_daemon
awww img "$img" "${TRANSITION[@]}" >/dev/null

mkdir -p "$(dirname "$STATE")"
printf '%s\n' "$img" > "$STATE"

wallust run "$img" >/dev/null 2>&1 || true
