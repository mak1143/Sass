#!/usr/bin/env bash
# Apply a theme: palette + wallpaper + app colours.
# Usage: theme-set.sh <theme> [wallpaper]
set -euo pipefail

ROOT="$HOME/.config/theme"
NAME="${1:-}"
[[ -n "$NAME" && -f "$ROOT/themes/$NAME/colors.toml" ]] || {
  echo "usage: theme-set.sh <theme> [wallpaper]" >&2
  echo "themes: $(ls "$ROOT/themes" | tr '\n' ' ')" >&2
  exit 1
}

TOML="$ROOT/themes/$NAME/colors.toml"
get() { sed -nE "s/^$1[[:space:]]*=[[:space:]]*\"([^\"]+)\".*/\1/p" "$TOML" | head -1; }

background=$(get background)
foreground=$(get foreground)
accent=$(get accent)
selection=$(get selection)
muted=$(get muted)
dark_bg=$(get dark_background)
lighter_bg=$(get lighter_background)
darker_bg=$(get darker_background)
light_fg=$(get light_foreground)
bright_fg=$(get bright_foreground)
red=$(get red);      bright_red=$(get bright_red)
green=$(get green);  bright_green=$(get bright_green)
yellow=$(get yellow); bright_yellow=$(get bright_yellow)
blue=$(get blue);    bright_blue=$(get bright_blue)
magenta=$(get magenta); bright_magenta=$(get bright_magenta)
cyan=$(get cyan);    bright_cyan=$(get bright_cyan)

: "${background:?}" "${foreground:?}" "${accent:?}"
: "${dark_bg:=$background}" "${darker_bg:=$background}" "${light_fg:=$foreground}"
: "${bright_fg:=$foreground}" "${muted:=$light_fg}" "${selection:=$muted}" "${lighter_bg:=$background}"
: "${red:=$foreground}" "${green:=$foreground}" "${yellow:=$foreground}"
: "${blue:=$foreground}" "${magenta:=$foreground}" "${cyan:=$foreground}"
: "${bright_red:=$red}" "${bright_green:=$green}" "${bright_yellow:=$yellow}"
: "${bright_blue:=$blue}" "${bright_magenta:=$magenta}" "${bright_cyan:=$cyan}"

hex_no_hash() { printf '%s' "${1#\#}"; }
rgba() { printf 'rgba(%sff)' "$(hex_no_hash "$1")"; }

# ---------------------------------------------------------------- wallpaper
pick_wallpaper() {
  local dirs=("$ROOT/backgrounds/$NAME" "$ROOT/backgrounds/global")
  local files=() d f
  for d in "${dirs[@]}"; do
    [[ -d "$d" ]] || continue
    while IFS= read -r f; do files+=("$f"); done < <(find "$d" -maxdepth 1 -type f \
      \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
  done
  if ((${#files[@]})); then
    printf '%s\n' "${files[RANDOM % ${#files[@]}]}"
  else
    printf '%s\n' "$ROOT/generated/$NAME.png"
  fi
}

IMG="${2:-}"
[[ -n "$IMG" ]] || IMG=$(pick_wallpaper)
[[ -f "$IMG" ]] || { "$ROOT/scripts/theme-generate-bg.sh" "$NAME" >/dev/null; IMG="$ROOT/generated/$NAME.png"; }

if ! pgrep -x awww-daemon >/dev/null; then
  setsid awww-daemon >/dev/null 2>&1 </dev/null &
  for _ in {1..50}; do pgrep -x awww-daemon >/dev/null && break; sleep 0.1; done
fi
awww img "$IMG" --transition-type any --transition-duration 1 --transition-fps 60 >/dev/null

# ---------------------------------------------------------------- waybar
cat > "$HOME/.config/waybar/wallust/colors-waybar.css" <<EOF
@define-color foreground $foreground;
@define-color background alpha($background,0.85);
@define-color cursor $accent;

@define-color color0 $dark_bg;
@define-color color1 $red;
@define-color color2 $green;
@define-color color3 $yellow;
@define-color color4 $blue;
@define-color color5 $magenta;
@define-color color6 $cyan;
@define-color color7 $foreground;
@define-color color8 $muted;
@define-color color9 $bright_red;
@define-color color10 $bright_green;
@define-color color11 $bright_yellow;
@define-color color12 $bright_blue;
@define-color color13 $bright_magenta;
@define-color color14 $bright_cyan;
@define-color color15 $bright_fg;
EOF
pkill -SIGUSR2 -x waybar 2>/dev/null || true

# ---------------------------------------------------------------- ghostty
cat > "$HOME/.config/ghostty/themes/$NAME.conf" <<EOF
background = $background
foreground = $foreground
cursor-color = $accent
selection-background = $selection
selection-foreground = $foreground
palette = 0=$dark_bg
palette = 1=$red
palette = 2=$green
palette = 3=$yellow
palette = 4=$blue
palette = 5=$magenta
palette = 6=$cyan
palette = 7=$foreground
palette = 8=$muted
palette = 9=$bright_red
palette = 10=$bright_green
palette = 11=$bright_yellow
palette = 12=$bright_blue
palette = 13=$bright_magenta
palette = 14=$bright_cyan
palette = 15=$bright_fg
EOF
if grep -q '^theme[[:space:]]*=' "$HOME/.config/ghostty/config"; then
  sed -i "s|^theme[[:space:]]*=.*|theme = $NAME.conf|" "$HOME/.config/ghostty/config"
else
  sed -i "1i theme = $NAME.conf" "$HOME/.config/ghostty/config"
fi
pkill -SIGUSR2 -x ghostty 2>/dev/null || true

# ---------------------------------------------------------------- kitty
cat > "$HOME/.config/kitty/current-theme.conf" <<EOF
background $background
foreground $foreground
selection_background $selection
selection_foreground $foreground
cursor $accent
color0 $dark_bg
color8 $muted
color1 $red
color9 $bright_red
color2 $green
color10 $bright_green
color3 $yellow
color11 $bright_yellow
color4 $blue
color12 $bright_blue
color5 $magenta
color13 $bright_magenta
color6 $cyan
color14 $bright_cyan
color7 $foreground
color15 $bright_fg
EOF
pkill -SIGUSR1 -x kitty 2>/dev/null || true

# ---------------------------------------------------------------- swaync
cat > "$HOME/.config/swaync/theme-colors.css" <<EOF
@define-color cc-bg alpha($dark_bg, 0.92);
@define-color noti-border-color alpha($accent, 0.35);
@define-color noti-bg $background;
@define-color noti-bg-hover $lighter_bg;
@define-color noti-bg-focus alpha($accent, 0.25);
@define-color noti-close-bg alpha($foreground, 0.10);
@define-color noti-close-bg-hover alpha($foreground, 0.16);
@define-color bg-selected $accent;
@define-color text-color $foreground;
@define-color accent $accent;
EOF
if ! grep -q 'theme-colors.css' "$HOME/.config/swaync/style.css"; then
  printf '\n@import url("theme-colors.css");\n' >> "$HOME/.config/swaync/style.css"
fi
swaync-client -rs >/dev/null 2>&1 || true

# ---------------------------------------------------------------- hyprland
cat > "$HOME/.config/hypr/settings/theme_colors.lua" <<EOF
-- Generated by theme-set.sh (<name>); do not edit by hand.
hl.config({ general = { col = { active_border = "$(rgba "$accent")", inactive_border = "$(rgba "$muted")" } } })
EOF
hyprctl keyword general:col.active_border "$(rgba "$accent")" >/dev/null 2>&1 || true
hyprctl keyword general:col.inactive_border "$(rgba "$muted")" >/dev/null 2>&1 || true

"$ROOT/scripts/theme-apps.sh" "$NAME" || true

# ---------------------------------------------------------------- state
printf '%s\n' "$NAME" > "$ROOT/current"
printf '%s\n' "$IMG" > "$ROOT/current-wallpaper"
notify-send -a theme "Theme: $NAME" "$(basename "$IMG")" -t 1500 2>/dev/null || true
