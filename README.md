# dotfiles

My Hyprland desktop, in one repo. Garuda Linux (Arch) · Hyprland (Lua) · Waybar ·
swaync · wallust + awww · GTK Adwaita.

## Layout

| Path | Contents |
|---|---|
| `.config/hypr/` | Hyprland: `hyprland.lua`, `settings/*.lua`, scripts, keybinds |
| `.config/waybar/` | bar: `config`, `modules/`, `style.css`, wallust palette |
| `.config/control-center/` | GTK4 control center (wifi/BT/volume/brightness/DND) |
| `.config/swaync/` | notification daemon + styling |
| `.config/wallust/` | palette templates |
| `.config/{ghostty,kitty,btop,nvim,tmux,mpv,zathura,yazi,cava,fastfetch}/` | app configs |
| `sass/` | Sass launcher — QML UI, CLI (`sass-learn`, `sass-settings`), config |
| `packages/explicit.txt` | installed explicit packages (reference for reinstall) |
| `AGENTS.md` | rules for agents working on this repo |

## Install

`install.sh` is **dry-run by default** and never overwrites without a backup.

```bash
git clone https://github.com/mrr-denys/dotfiles ~/Development/dotfiles
cd ~/Development/dotfiles
./install.sh              # show what would be linked
./install.sh --apply      # link into $HOME (backup in ~/.dotfiles-backup/<ts>)
```

Then reload:

```bash
hyprctl reload
pkill -x waybar; setsid waybar >/dev/null 2>&1 &
```

## Keybinds (SUPER)

| Key | Action |
|---|---|
| `Return` / `K` | terminal (ghostty / kitty) |
| `Space` | launcher |
| `F` | file manager |
| `Q` | close window |
| `SHIFT+D` | app drawer (nwg-drawer) |
| `SHIFT+E` | power menu |
| `S` | region screenshot → satty |
| `SHIFT+C` | random wallpaper + palette |
| `SHIFT+G` | (brain) |
| `SHIFT+R` | reload Hyprland |
| `H J K L` | focus left/down/up/right |
| `CTRL + h/j/k/l` | resize |
| `SHIFT + 1..0` | move window to workspace |
| `1..0` | switch workspace (instant, no slide) |

## Design rules

- Minimal: no unused packages, services, or configs.
- Adopted third-party settings are renamed to our own semantic names — never
  vendored under upstream names.
- `settings/*.conf` twins do not exist; Hyprland loads Lua only.
- Shadows off, blur on, gaps 5/10, border 2, rounding 0.

## Credits

Structure inspired by the Arch/Hyprland dotfiles community (Hyprlust, omarchy).
Adopted ideas are re-implemented and renamed, not copied wholesale.

## Screenshots

<img width="1440" height="900" alt="Sass launcher" src="https://github.com/user-attachments/assets/b98b1106-9b0d-4bb5-a030-fcb59524d19f" />

<img width="1425" height="900" alt="Sass launcher" src="https://github.com/user-attachments/assets/f042a870-a0fa-4896-822c-c1414cb30497" />

<img width="1440" height="900" alt="Sass launcher" src="https://github.com/user-attachments/assets/1b6ec376-6364-4ff2-bf55-cbebcc80a8ae" />

## Themes

Eleven palettes ship in `.config/theme/themes/`: catppuccin, ethereal,
everforest, gruvbox, jade-horse, kanagawa, last-horizon, lumon, miasma, nord,
tokyo-night.

- `SUPER+CTRL+T` — theme picker (palette + wallpaper together)
- `SUPER+CTRL+W` — next wallpaper for the current theme
- bar palette icon — left click picker, right click next wallpaper

Add a wallpaper to `~/.config/theme/backgrounds/<theme>/` (that theme only) or
`~/.config/theme/backgrounds/global/` (every theme). The switcher picks one at
random and the palette always comes from the theme's `colors.toml`.
