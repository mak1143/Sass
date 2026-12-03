#!/usr/bin/env bash
# Install the Omarchy/Sass customizations in this directory.
# Every existing target is backed up before being replaced.

set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
stamp=$(date +%s)
zen_profile="$HOME/.config/zen/ikz19o4s.Default (release)"

install_file() {
  local src=$1 dst=$2
  [[ -f $src ]] || { echo "missing source: $src" >&2; return 1; }
  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst ]]; then
    cp -a "$dst" "$dst.bak.$stamp"
    echo "backup    $dst -> $dst.bak.$stamp"
  fi
  cp -a "$src" "$dst"
  echo "installed $dst"
}

install_file "$here/bin/sass-learn"                    "$HOME/.local/bin/sass-learn"
install_file "$here/bin/sass-settings"                 "$HOME/.local/bin/sass-settings"
install_file "$here/config/sass/learning.jsonc"        "$HOME/.config/sass/learning.jsonc"
install_file "$here/config/sass/config.json"           "$HOME/.config/sass/config.json"
install_file "$here/config/omarchy/extensions/omarchy-menu.jsonc" "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
install_file "$here/config/mpv/mpv.conf"               "$HOME/.config/mpv/mpv.conf"
install_file "$here/config/chromium-flags.conf"        "$HOME/.config/chromium-flags.conf"
install_file "$here/applications/sass-settings.desktop" "$HOME/.local/share/applications/sass-settings.desktop"
install_file "$here/plugin/ui/LauncherWindow.qml"      "$HOME/.config/omarchy/plugins/hyprlustdennis.sass/ui/LauncherWindow.qml"
install_file "$here/docs/hacking-roadmap.md"           "$HOME/Development/hacking-roadmap.md"
install_file "$here/waybar/scripts/vpn-status"         "$HOME/.config/waybar/scripts/vpn-status"
install_file "$here/waybar/scripts/vpn-toggle"         "$HOME/.config/waybar/scripts/vpn-toggle"
install_file "$here/waybar/scripts/protonvpn-wg-setup" "$HOME/.local/bin/protonvpn-wg-setup"
if [[ -d $zen_profile ]]; then
  install_file "$here/browser/zen-user.js" "$zen_profile/user.js"
else
  echo "skipped   Zen profile not found: $zen_profile"
fi

chmod 755 "$HOME/.local/bin/sass-learn" "$HOME/.local/bin/sass-settings" \
  "$HOME/.config/waybar/scripts/vpn-status" \
  "$HOME/.config/waybar/scripts/vpn-toggle" \
  "$HOME/.local/bin/protonvpn-wg-setup"

"$HOME/.local/bin/sass-learn" sync

if command -v omarchy-shell >/dev/null 2>&1; then
  omarchy-shell -q shell rescanPlugins >/dev/null 2>&1 || true
fi

cat <<'DONE'

Installed. For hardware video decode (fan fix), run once:
  sudo pacman -S --needed libva-intel-driver libva-utils

Then restart Chromium/Zen and verify with `vainfo` and chrome://gpu.
DONE
