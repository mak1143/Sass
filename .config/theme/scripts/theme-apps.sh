#!/usr/bin/env bash
# Apply a theme's palette to apps not covered by theme-set.sh's direct writers.
set -euo pipefail

ROOT="$HOME/.config/theme"
NAME="${1:?usage: theme-apps.sh <theme>}"
TOML="$ROOT/themes/$NAME/colors.toml"
get() { sed -nE "s/^$1[[:space:]]*=[[:space:]]*\"([^\"]+)\".*/\1/p" "$TOML" | head -1; }

bg=$(get background); fg=$(get foreground); accent=$(get accent)
muted=$(get muted); sel=$(get selection); mode=$(get mode)
dark=$(get dark_background)
red=$(get red); green=$(get green); yellow=$(get yellow)
blue=$(get blue); magenta=$(get magenta); cyan=$(get cyan)

# ------------------------------------------------------------------ btop
if [[ -d "$HOME/.config/btop" ]]; then
  {
    printf 'theme[%s]\n' "$NAME"
    printf 'main_bg = "%s"\nmain_fg = "%s"\ntitle = "%s"\nhi_fg = "%s"\n' "$bg" "$fg" "$fg" "$accent"
    printf 'selected_bg = "%s"\nselected_fg = "%s"\ninactive_fg = "%s"\ngraph_text = "%s"\n' "$sel" "$fg" "$muted" "$muted"
    printf 'cpu_box = "%s"\nmem_box = "%s"\nnet_box = "%s"\nproc_box = "%s"\ndiv_line = "%s"\n' "$muted" "$muted" "$muted" "$muted" "$muted"
    printf 'temp_start = "%s"\ntemp_mid = "%s"\ntemp_end = "%s"\n' "$green" "$yellow" "$red"
    printf 'cpu_start = "%s"\ncpu_mid = "%s"\ncpu_end = "%s"\n' "$blue" "$yellow" "$red"
    printf 'free_start = "%s"\nfree_mid = "%s"\nfree_end = "%s"\n' "$green" "$yellow" "$red"
    printf 'cached_start = "%s"\ncached_mid = "%s"\ncached_end = "%s"\n' "$cyan" "$blue" "$magenta"
    printf 'available_start = "%s"\navailable_mid = "%s"\navailable_end = "%s"\n' "$yellow" "$red" "$magenta"
    printf 'used_start = "%s"\nused_mid = "%s"\nused_end = "%s"\n' "$blue" "$cyan" "$green"
    printf 'download_start = "%s"\ndownload_mid = "%s"\ndownload_end = "%s"\n' "$blue" "$cyan" "$magenta"
    printf 'upload_start = "%s"\nupload_mid = "%s"\nupload_end = "%s"\n' "$magenta" "$red" "$yellow"
    printf 'process_start = "%s"\nprocess_mid = "%s"\nprocess_end = "%s"\n' "$blue" "$cyan" "$magenta"
  } > "$HOME/.config/btop/themes/$NAME.theme"
  sed -i "s|^color_theme = .*|color_theme = \"$HOME/.config/btop/themes/$NAME.theme\"|" "$HOME/.config/btop/btop.conf"
  pkill -USR2 -x btop 2>/dev/null || true
fi

# ------------------------------------------------------------------ tmux
if [[ -f "$HOME/.config/tmux/tmux.conf" ]]; then
  {
    printf 'set -g status-style "bg=%s,fg=%s"\n' "$dark" "$fg"
    printf 'set -g status-left-style "bg=%s,fg=%s"\n' "$dark" "$accent"
    printf 'set -g status-right-style "bg=%s,fg=%s"\n' "$dark" "$muted"
    printf 'set -g window-status-style "bg=%s,fg=%s"\n' "$dark" "$muted"
    printf 'set -g window-status-current-style "bg=%s,fg=%s,bold"\n' "$sel" "$accent"
    printf 'set -g window-status-activity-style "bg=%s,fg=%s"\n' "$dark" "$yellow"
    printf 'set -g pane-border-style "fg=%s"\n' "$muted"
    printf 'set -g pane-active-border-style "fg=%s"\n' "$accent"
    printf 'set -g message-style "bg=%s,fg=%s"\n' "$dark" "$fg"
    printf 'set -g message-command-style "bg=%s,fg=%s"\n' "$dark" "$accent"
    printf 'set -g mode-style "bg=%s,fg=%s"\n' "$sel" "$fg"
  } > "$HOME/.config/tmux/theme.conf"
  if ! grep -q 'theme.conf' "$HOME/.config/tmux/tmux.conf"; then
    printf '\nsource-file -q ~/.config/tmux/theme.conf\n' >> "$HOME/.config/tmux/tmux.conf"
  fi
  tmux source-file "$HOME/.config/tmux/tmux.conf" >/dev/null 2>&1 || true
fi

# ------------------------------------------------------------------ GTK mode
if command -v gsettings >/dev/null 2>&1; then
  if [[ "$mode" == "light" ]]; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita' 2>/dev/null || true
  else
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true
  fi
fi
