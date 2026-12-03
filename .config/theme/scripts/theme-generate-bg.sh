#!/usr/bin/env bash
# Draw a subtle wallpaper from a theme's own palette (fallback background).
set -euo pipefail
ROOT="$HOME/.config/theme"
NAME="${1:?usage: theme-generate-bg.sh <theme>}"
TOML="$ROOT/themes/$NAME/colors.toml"
get() { sed -nE "s/^$1[[:space:]]*=[[:space:]]*\"([^\"]+)\".*/\1/p" "$TOML" | head -1; }
bg=$(get background); dark=$(get darker_background); accent=$(get accent)
mkdir -p "$ROOT/generated"
magick -size 1920x1080 "gradient:${bg}-${dark}" -fill "$accent" -colorize 10% \
  -blur 0x0 "$ROOT/generated/$NAME.png"
