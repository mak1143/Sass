# Omarchy / Sass customizations

Version-controlled snapshot of the local customizations made on this laptop.
Everything here is user-space and survives Omarchy updates except the Sass
plugin UI file (see the caveat below).

## Contents

| Path | Installs to |
| --- | --- |
| `bin/sass-learn` | `~/.local/bin/sass-learn` |
| `bin/sass-settings` | `~/.local/bin/sass-settings` |
| `config/sass/learning.jsonc` | `~/.config/sass/learning.jsonc` |
| `config/sass/config.json` | `~/.config/sass/config.json` |
| `config/omarchy/extensions/omarchy-menu.jsonc` | `~/.config/omarchy/extensions/omarchy-menu.jsonc` |
| `config/mpv/mpv.conf` | `~/.config/mpv/mpv.conf` |
| `config/chromium-flags.conf` | `~/.config/chromium-flags.conf` |
| `applications/sass-settings.desktop` | `~/.local/share/applications/sass-settings.desktop` |
| `plugin/ui/LauncherWindow.qml` | `~/.config/omarchy/plugins/hyprlustdennis.sass/ui/LauncherWindow.qml` |
| `browser/zen-user.js` | `~/.config/zen/ikz19o4s.Default (release)/user.js` |
| `docs/hacking-roadmap.md` | `~/Development/hacking-roadmap.md` |
| `waybar/scripts/vpn-status` | `~/.config/waybar/scripts/vpn-status` |
| `waybar/scripts/vpn-toggle` | `~/.config/waybar/scripts/vpn-toggle` |
| `waybar/scripts/protonvpn-wg-setup` | `~/.local/bin/protonvpn-wg-setup` |

`plugin/ui/LauncherWindow.qml.upstream` is the unmodified plugin file used as
the baseline for `launcher-quickai-sass-bottom.patch`.

## Install

```sh
./install.sh
```

The script backs up every existing target with a `.bak.<epoch>` suffix before
copying. It then runs `sass-learn sync` and rescans the shell plugins.

## What the customizations do

- **Learning modules**: `sass-learn` renders `config/sass/learning.jsonc` into
  the Omarchy/Sass menu (`Learn -> My Learning`). Tracks: Excel, Backend,
  Frontend, Design, Hacking.
  - `sass-learn add-track` / `add-item` / `remove-track` / `edit`
  - `sass-learn next [--open] [--track <id>]`
  - `sass-learn setup-sync <git-url>` for desktop/laptop sync
  - `sass-learn validate` / `doctor`
- **Hacking roadmap**: `docs/hacking-roadmap.md` is the detailed 14-stage
  reference opened by the Hacking track.
- **Sass launcher UI**:
  - Top-right **Quick AI** pill (or `Alt+Enter`): opens the default browser at
    an AI search with the current query.
    - Default: `https://www.perplexity.ai/search?q=%s`
    - Override with `SASS_QUICK_AI` (use `%s` for the query), e.g. in
      `~/.config/environment.d/90-sass.conf`:
      `SASS_QUICK_AI=https://chatgpt.com/?q=%s`
  - The old **All** filter pill is removed; the filter is still available with
    `Ctrl+P`.
  - Bottom-left shows the Sass mark and title; bottom-right keeps
    `Run` / `Actions`.
- **Sass settings**: `sass-settings` (also `Sass Settings` desktop entry and
  the `Sass Launcher` menu) edits window mode, escape behavior, navigation,
  search sensitivity, zoom, timeouts, clock, currency rates and log level; it
  also runs the doctor and reloads the launcher.
- **Video decode / fan**: mpv, Chromium and Zen are configured for VA-API.
  The driver itself must be installed once:

  ```sh
  sudo pacman -S --needed libva-intel-driver libva-utils
  ```

- **Waybar VPN pill**: `waybar/scripts/vpn-status` turns Waybar's network slot
  into an iOS Control Center-style pill (blue globe, **VPN**, **On**) while a
  ProtonVPN WireGuard connection is active, and keeps the normal wifi glyph
  when it is not. Import a Proton `.conf` with `protonvpn-wg-setup` and click
  the slot to toggle. See `waybar/README.md` for the two config snippets.
## Caveat

`~/.config/omarchy/plugins/hyprlustdennis.sass` is a marketplace plugin
clone. `omarchy plugin update hyprlustdennis.sass` will overwrite
`ui/LauncherWindow.qml`. Re-apply this snapshot (or re-run `install.sh`) after
updating the plugin. Keep the patch for reference.

## Note

`config/omarchy/extensions/omarchy-menu.jsonc` contains personal curriculum
entries. Review before publishing this repository.
