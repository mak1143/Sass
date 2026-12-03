# AGENTS.md — dotfiles

Single source of truth for this desktop. Public repo: `github.com/mrr-denys/dotfiles`.
`.config/` mirrors `$HOME/.config`; dotted files at the repo root mirror `$HOME`.

## System facts

| Item | Value |
|---|---|
| Distro | Garuda Linux (Arch base) |
| Compositor | Hyprland, **Lua** config (`hyprland.lua`), no `hyprland.conf` |
| Bar | Waybar 0.15 — `1200x34`, margins `50/50/5` |
| Notifications | swaync (mako not used) |
| Wallpaper/palette | `awww` + `wallust` |
| GTK theme | Adwaita (deliberate — the Garuda Sweet purple was removed) |
| Fonts | Iosevka Nerd Font Propo (bar), JetBrainsMono NF (terminals) |
| File manager | Nautilus |
| Launcher | Sass (`sass/`) — under active development |

## Layout

```
.config/hypr/            Hyprland config (hyprland.lua + settings/*.lua + scripts/ + brain/)
.config/waybar/          bar config, modules, style.css, wallust template output
.config/control-center/  GTK4 control center (cc.py)
.config/swaync/          notification daemon
.config/wallust/         palette templates
.config/theme/           theme engine: themes/<name>/colors.toml, backgrounds/, scripts/
.config/{ghostty,kitty,btop,nvim,tmux,mpv,zathura,yazi,cava,fastfetch,nwg-drawer}/
.config/{gtk-3.0,gtk-4.0,qt5ct,qt6ct,environment.d}/
sass/                    Sass launcher: QML UI (plugin/ui), CLI (bin/), config/
packages/                explicit package lists (pacman)
install.sh               symlink installer (dry-run by default)
```

## Hard rules

1. **Never commit:** `.ssh/`, `.git-credentials`, `.pki/`, `.local/`, `.cache/`,
   browser profiles, VM images, `node_modules/`, tmux plugins, mpv script packs,
   editor/agent session data (`.config/{Code,nvm,opencode}`), `.rice-backup/`.
2. **No upstream naming.** Anything adopted from another project is renamed to a
   semantic name of ours. No `omarchy_*` files, no upstream plugin/module names in
   paths. Values may be upstream-derived; the labels are ours.
3. **`.lua` only.** `settings/*.conf` twins are dead weight — Hyprland loads only Lua.
4. **Generated files stay out:** `waybar/wallust/colors-waybar.css`, caches, logs.
5. **Secrets:** `.npmrc`/`.gitconfig` are committed only while token-free. Check
   before every push (`grep -iE 'token|_auth|password' .npmrc .gitconfig`).

## Hyprland load order

`hyprland.lua` requires settings in this order (later wins):

```
monitor → background → eye_protection → status_bar → window_gaps → corners →
blur_system → manual_settings → animations → shadow_* → border_* → layouts →
control_center → desktop_look → desktop_motion → window_rules → layer_rules
```

- `desktop_look.lua` — gaps 5/10, border 2, rounding 0, shadow off
- `desktop_motion.lua` — curves + `popin 87%`; **workspaces have no slide** (`enabled = false`)
- `window_rules.lua` — auto-float utilities
- `animations.lua` is superseded by `desktop_motion.lua`; `animations-high.lua` is unused

## Reload / verify

```bash
hyprctl reload && hyprctl configerrors        # must print nothing
pkill -SIGUSR2 -x waybar                      # style hot-reload
pkill -x waybar; setsid waybar >/dev/null 2>&1 &
```

## Debloat register

| Removed | Why |
|---|---|
| `python-pygame` | unused game lib |
| `modem-manager-gui` | no cellular modem |
| `gucharmap` | character map never used |
| `cmatrix` | novelty |
| `eog` | Nautilus handles images |
| `freebuff` (npm + config) | unused |
| `mpd`, `ModemManager` services | disabled — no music daemon, no modem |
| `~/.config/{go,go_1}` | Go toolchain not installed |
| `.bash_history`, `.zhistory`, `.python_history`, `.sqlite_history`, `.node_repl_history`, `.viminfo`, `.zcompdump`, `.wget-hsts` | history junk |

**Kept:** `libvirt`/VMs, `ollama`, `proton-vpn-cli`, `sshd`, `tailscaled`, `avahi`,
`obs-studio`, `deluge-gtk`, `libreoffice`, `google-chrome-for-testing`,
Kvantum/qt5ct/qt6ct, jamesdsp, Playwright browsers, Garuda settings stack.

## Verification checklist

- [ ] `hyprctl configerrors` empty
- [ ] waybar alive, no tofu glyphs
- [ ] wallpaper + palette restored after reboot
- [ ] GTK apps open with Adwaita (no purple)
- [ ] animations on, workspace switch instant
- [ ] `SUPER+S` (brain), `SUPER+SHIFT+G`, `SUPER+SHIFT+C` (random wallpaper) work
- [ ] no `.conf` twins, no `*.bak` files in the tree

## Themes

`~/.config/theme/` is the single source for palette + wallpaper. Themes are
`themes/<name>/colors.toml` (omarchy palette format, values only — no upstream
code or names). Switching is done by `scripts/theme-set.sh <name>`:

1. reads `colors.toml`
2. picks a wallpaper (see below) and sets it with `awww`
3. writes Waybar CSS, Ghostty theme, Kitty theme, swaync colours
4. sets Hyprland border colours live and persists them in
   `hypr/settings/theme_colors.lua`
5. records `current` + `current-wallpaper` for login restore

**Adding a wallpaper**

- one theme: `~/.config/theme/backgrounds/<theme>/` (jpg/png/webp)
- any theme: `~/.config/theme/backgrounds/global/`
- no custom file: `generated/<theme>.png`, drawn from the palette

Wallpapers are picked at random within those folders; `SUPER+CTRL+W` cycles
them, `SUPER+CTRL+T` opens the theme picker.

Generated at runtime and **not** committed: `theme/generated/`, `theme/current`,
`theme/current-wallpaper`, `waybar/wallust/colors-waybar.css`,
`swaync/theme-colors.css`, `ghostty/themes/*.conf`, `kitty/current-theme.conf`.
