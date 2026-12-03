#!/usr/bin/env bash
# wallust theme selector using rofi

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/.config/hypr/wallpapers}"
THEMES_DIR="${THEMES_DIR:-$HOME/.config/wallust/themes}"

# Collect wallpapers
mapfile -t walls < <(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.webp" \) 2>/dev/null | sort)
mapfile -t themes < <(find "$THEMES_DIR" -type f -name "*.toml" 2>/dev/null | xargs -r basename -a | sed 's/\.toml$//' | sort)

# Build rofi options
options=()
for w in "${walls[@]}"; do
    options+=("🖼  $(basename "$w")")
done
for t in "${themes[@]}"; do
    options+=("🎨  $t (preset)")
done

choice=$(printf '%s\n' "${options[@]}" | rofi -dmenu -i -p "Theme Selector" -theme ~/.config/rofi/menu.d/wallpaper.rasi 2>/dev/null || \
         printf '%s\n' "${options[@]}" | rofi -dmenu -i -p "Theme Selector")

[[ -z $choice ]] && exit 0

if [[ $choice == "🖼  "* ]]; then
    wp="${choice#🖼  }"
    wp_path=$(find "$WALLPAPER_DIR" -name "$wp" | head -1)
    [[ -n $wp_path ]] && matugen image "$wp_path" 2>/dev/null || wallust run "$wp_path"
elif [[ $choice == "🎨  "* ]]; then
    theme="${choice#🎨  }"
    theme="${theme% (preset)}"
    wallust run "$THEMES_DIR/$theme.toml"
fi
