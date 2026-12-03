# Waybar VPN pill (ProtonVPN + WireGuard)

The same network slot shows:

- **VPN off** — the normal Waybar wifi glyph (or ethernet/disconnected glyph).
- **VPN on** — an iOS Control Center-style white pill: blue globe, **VPN**,
  and **On**, driven by NetworkManager state.

Click the slot to toggle the WireGuard connection; right-click opens Omarchy's
network panel; middle-click toggles the network radio.

## Files

| File | Purpose |
| --- | --- |
| `scripts/vpn-status` | Waybar custom module. Emits JSON with text/tooltip/class. |
| `scripts/vpn-toggle` | Brings the ProtonVPN WireGuard connection up or down. |
| `scripts/protonvpn-wg-setup` | Imports a Proton `.conf` into NetworkManager. |
| `config.snippet.jsonc` | Module definition to merge into `config.jsonc`. |
| `style.snippet.css` | Pill and off-state styles to merge into `style.css`. |

## 1. Install the scripts

```sh
./install.sh
```

or copy them by hand:

```sh
install -Dm755 waybar/scripts/vpn-status        ~/.config/waybar/scripts/vpn-status
install -Dm755 waybar/scripts/vpn-toggle        ~/.config/waybar/scripts/vpn-toggle
install -Dm755 waybar/scripts/protonvpn-wg-setup ~/.local/bin/protonvpn-wg-setup
```

## 2. Wire the module into Waybar

In `~/.config/waybar/config.jsonc`:

1. Replace `"network"` with `"custom/network"` in `modules-right`.
2. Add the `custom/network` block from `config.snippet.jsonc`.

In `~/.config/waybar/style.css`, add `#custom-network` to the shared module
selector and append the rest of `style.snippet.css`.

Then reload: `pkill -SIGUSR2 waybar`.

## 3. Get a ProtonVPN WireGuard config

1. Sign in at <https://account.protonvpn.com>.
2. Go to **Downloads → WireGuard configuration**.
3. Pick a server and download the `.conf` file.
4. Rename it to **under 15 characters** (WireGuard interface-name limit),
   e.g. `proton-us.conf`.

## 4. Import it into NetworkManager

```sh
protonvpn-wg-setup ~/Downloads/proton-us.conf
```

The script imports the file, renames the connection to `ProtonVPN`, disables
autoconnect, and gives the current user permission to bring it up/down
without a polkit prompt. It needs `sudo`, so run it in a terminal.

Optional extras:

```sh
sudo pacman -S --needed wireguard-tools   # wg / wg-quick for diagnostics
nm-connection-editor                      # GUI editing (optional)
```

## 5. Use it

- Click the network slot in Waybar: VPN connects, the wifi icon becomes the
  iOS pill; click again to disconnect.
- `vpn-toggle` does the same from a terminal.
- `nmcli connection up ProtonVPN` / `down` also work.

## Notes

- The connection name can be changed with
  `PROTONVPN_CONNECTION=MyVPN protonvpn-wg-setup ...`; the toggle script
  otherwise falls back to the first WireGuard connection.
- The status module polls `nmcli` every 3 seconds, and refreshes immediately
  after a click.
- `VPN_STATUS_FAKE=on scripts/vpn-status` previews the pill without a VPN.
