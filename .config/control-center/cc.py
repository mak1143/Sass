#!/usr/bin/env python3
"""macOS-style control center for Hyprland.

Tiles: Wi-Fi (with network list), Bluetooth (with device list), display
brightness, output volume, focus/DND, plus quick actions.
"""
import os
import re
import signal
import subprocess
import sys

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, GLib, Gtk  # noqa: E402

APP_ID = "cc"
PIDFILE = "/tmp/hypr-cc.pid"

CSS = b"""
window { background: transparent; }
.frame {
  background: rgba(24, 26, 28, 0.96);
  border-radius: 22px;
  border: 1px solid rgba(255, 255, 255, 0.09);
  padding: 14px;
}
.tile {
  background: rgba(52, 56, 60, 0.85);
  border-radius: 16px;
  padding: 12px;
}
.tile:hover { background: rgba(62, 66, 72, 0.9); }
.tile-title { font-size: 15px; font-weight: 700; color: #f2f4f5; }
.tile-sub { font-size: 11px; color: #a8b0b6; }
.row { padding: 2px 0; }
.icon { font-family: "Iosevka Nerd Font Propo"; font-size: 16px;
        color: #e8ecee; }
.header { font-size: 12px; font-weight: 700; color: #8d969c;
          letter-spacing: 1px; }
button.flat { background: transparent; border: none; box-shadow: none;
              padding: 0; }
button.flat:hover { background: transparent; }
switch { border-radius: 100px; background: rgba(255,255,255,0.16); }
switch:checked { background: #30d158; }
switch > slider { background: #ffffff; }
scale trough { min-height: 6px; border-radius: 100px;
               background: rgba(255,255,255,0.16); }
scale highlight { border-radius: 100px; background: #ffffff; }
scale slider { background: #ffffff; min-width: 16px; min-height: 16px;
               border-radius: 100px; }
.pill {
  background: rgba(52, 56, 60, 0.85);
  border-radius: 14px;
  padding: 10px;
}
.pill:hover { background: rgba(62, 66, 72, 0.9); }
.net-list, .net-list row, .net-list list { background: transparent; }
.net-row { padding: 7px 8px; border-radius: 10px; margin: 1px 2px; }
.net-row:hover { background: rgba(255, 255, 255, 0.07); }
.net-active { color: #ffffff; font-weight: 700; }
.net-idle { color: #d7dde1; }
.net-lock { color: #8d969c; font-size: 11px; }
scrollbar { opacity: 0; }
entry { background: rgba(0,0,0,0.3); border-radius: 8px;
        border: 1px solid rgba(255,255,255,0.12); color: #fff; }
"""


def run(cmd, timeout=4):
    """Run a command, return stdout or '' on failure."""
    try:
        p = subprocess.run(
            cmd, shell=isinstance(cmd, str), capture_output=True,
            text=True, timeout=timeout,
        )
        return p.stdout if p.returncode == 0 else ""
    except Exception:
        return ""


# ---------------------------------------------------------------- helpers
def wifi_enabled():
    return run(["nmcli", "radio", "wifi"]).strip() == "enabled"


def wifi_current():
    out = run(["nmcli", "-t", "-f", "IN-USE,SSID", "device", "wifi"])
    for line in out.splitlines():
        active, _, ssid = line.partition(":")
        if active.strip() == "*":
            return ssid.replace("\\:", ":")
    return ""


def wifi_list():
    out = run(["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY",
               "device", "wifi", "list"], timeout=12)
    seen, rows = set(), []
    for line in out.splitlines():
        parts = re.split(r"(?<!\\):", line)
        if len(parts) < 4:
            continue
        active, ssid, signal_, security = parts[0], parts[1], parts[2], parts[3]
        ssid = ssid.replace("\\:", ":").strip()
        if not ssid or ssid in seen:
            continue
        seen.add(ssid)
        try:
            strength = int(signal_)
        except ValueError:
            strength = 0
        rows.append({
            "ssid": ssid,
            "signal": strength,
            "secure": bool(security.strip()),
            "active": active.strip() == "*",
        })
    rows.sort(key=lambda r: (not r["active"], -r["signal"]))
    return rows


def bt_enabled():
    return "Powered: yes" in run(["bluetoothctl", "show"])


def bt_devices():
    out = run(["bluetoothctl", "devices", "Paired"])
    devs = []
    for line in out.splitlines():
        m = re.match(r"Device ([0-9A-F:]{17}) (.*)", line)
        if m:
            mac, name = m.groups()
            info = run(["bluetoothctl", "info", mac])
            devs.append({
                "mac": mac,
                "name": name.strip() or mac,
                "connected": "Connected: yes" in info,
            })
    return devs


def volume_percent():
    out = run(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
    m = re.search(r"Volume:\s*([0-9.]+)", out)
    if not m:
        return 50
    pct = round(float(m.group(1)) * 100)
    return pct if "MUTED" not in out else 0


def brightness_percent():
    cur = run(["brightnessctl", "get"]).strip()
    mx = run(["brightnessctl", "max"]).strip()
    try:
        return round(int(cur) * 100 / int(mx))
    except Exception:
        return 50


def dnd_on():
    out = run(["swaync-client", "-D"], timeout=2).strip()
    return out == "true"


# ---------------------------------------------------------------- widgets
def icon_label(name, size=16):
    lbl = Gtk.Label()
    lbl.set_markup(
        f'<span font_family="Iosevka Nerd Font Propo" '
        f'font_size="{size * 1024}">{name}</span>'
    )
    lbl.add_css_class("icon")
    lbl.set_size_request(22, 22)
    return lbl


class SliderTile(Gtk.Box):
    def __init__(self, title, glyph, getter, setter, suffix="%"):
        super().__init__(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        self.add_css_class("tile")
        self.setter = setter
        self.suffix = suffix
        head = Gtk.Box(spacing=8)
        head.append(icon_label(glyph))
        tl = Gtk.Label(label=title, xalign=0)
        tl.add_css_class("tile-title")
        self.value = Gtk.Label(xalign=1)
        self.value.add_css_class("tile-sub")
        head.append(tl)
        head.append(self.value)
        tl.set_hexpand(True)
        self.append(head)

        self.scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
        self.scale.set_draw_value(False)
        self.scale.set_hexpand(True)
        self.scale.set_value(getter())
        self.scale.connect("value-changed", self._changed)
        self.append(self.scale)
        self.value.set_text(f"{int(self.scale.get_value())}{suffix}")

    def _changed(self, scale):
        val = int(scale.get_value())
        self.value.set_text(f"{val}{self.suffix}")
        self.setter(val)


class ToggleTile(Gtk.Box):
    def __init__(self, title, glyph, getter, setter, subtitle=None):
        super().__init__(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        self.add_css_class("tile")
        self.setter = setter
        text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        tl = Gtk.Label(label=title, xalign=0)
        tl.add_css_class("tile-title")
        self.sub = Gtk.Label(label=subtitle or "", xalign=0)
        self.sub.add_css_class("tile-sub")
        text.append(tl)
        text.append(self.sub)
        text.set_hexpand(True)
        self.append(icon_label(glyph))
        self.append(text)
        self.switch = Gtk.Switch()
        self.switch.set_active(getter())
        self.switch.set_valign(Gtk.Align.CENTER)
        self.switch.connect("state-set", self._toggled)
        self.append(self.switch)

    def _toggled(self, switch, state):
        self.setter(state)
        return False


class ControlCenter(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app)
        self.set_decorated(False)
        self.set_resizable(False)
        self.set_default_size(380, -1)
        self.set_title("Control Center")

        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        outer.add_css_class("frame")
        self.set_child(outer)

        header = Gtk.Label(label="CONTROL CENTER", xalign=0)
        header.add_css_class("header")
        outer.append(header)

        # --- connectivity
        self.wifi_tile = ToggleTile(
            "Wi-Fi", "\uF1EB", wifi_enabled, self.toggle_wifi,
            subtitle=wifi_current() or "Off",
        )
        # make the whole tile open the network list on click
        click = Gtk.GestureClick()
        click.connect("released", lambda *_: self.show_networks())
        self.wifi_tile.add_controller(click)
        outer.append(self.wifi_tile)

        self.net_list = Gtk.ListBox()
        self.net_list.set_selection_mode(Gtk.SelectionMode.NONE)
        self.net_list.add_css_class("net-list")
        self.net_scroll = Gtk.ScrolledWindow()
        self.net_scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        self.net_scroll.set_max_content_height(220)
        self.net_scroll.set_propagate_natural_height(True)
        self.net_scroll.set_child(self.net_list)
        self.net_scroll.set_visible(False)
        outer.append(self.net_scroll)

        self.bt_tile = ToggleTile(
            "Bluetooth", "\U000F00AF", bt_enabled, self.toggle_bt,
            subtitle="On" if bt_enabled() else "Off",
        )
        outer.append(self.bt_tile)

        # --- brightness + volume side by side
        row = Gtk.Box(spacing=10, homogeneous=True)
        self.bright = SliderTile("Display", "\U000F0599", brightness_percent,
                                 lambda v: run(["brightnessctl", "set", f"{v}%"]))
        self.vol = SliderTile("Sound", "\U000F057E", volume_percent,
                              lambda v: run(["wpctl", "set-volume",
                                             "@DEFAULT_AUDIO_SINK@", f"{v}%"]))
        row.append(self.bright)
        row.append(self.vol)
        outer.append(row)

        # --- focus
        self.dnd = ToggleTile(
            "Focus", "\U000F0594", dnd_on, self.toggle_dnd,
            subtitle="Do Not Disturb" if dnd_on() else "Off",
        )
        outer.append(self.dnd)

        # --- quick actions
        actions = Gtk.Box(spacing=8, homogeneous=True)
        for glyph, label, cb in (
            ("\U000F009A", "Notifications", self.open_notifications),
            ("\U000F0489", "Wallpaper", self.open_wallpaper),
            ("\U000F033E", "Lock", self.lock_screen),
        ):
            btn = Gtk.Button()
            btn.add_css_class("pill")
            box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
            box.append(icon_label(glyph))
            lab = Gtk.Label(label=label)
            lab.add_css_class("tile-sub")
            box.append(lab)
            btn.set_child(box)
            btn.connect("clicked", lambda _b, f=cb: f())
            actions.append(btn)
        outer.append(actions)

        self._was_active = False
        self._dialog_open = False
        self.connect("notify::is-active", self._on_active)

        esc = Gtk.EventControllerKey()
        esc.connect("key-pressed", self.on_key)
        self.add_controller(esc)

        GLib.timeout_add_seconds(5, self.refresh)
        if os.environ.get("CC_SHOW_NETWORKS") == "1":
            GLib.timeout_add_seconds(1, self.show_networks)
        GLib.timeout_add_seconds(1, self.refresh)

    # ------------------------------------------------------------ actions
    def _on_active(self, *_a):
        if self.get_property("is-active"):
            self._was_active = True
        elif self._was_active and not self._dialog_open:
            GLib.timeout_add(150, self._close_if_inactive)

    def _close_if_inactive(self):
        if not self.get_property("is-active") and not self._dialog_open:
            self.close()
        return False

    def on_key(self, _c, keyval, _code, _state):
        if keyval == Gdk.KEY_Escape:
            self.close()
            return True
        return False

    def refresh(self):
        self.wifi_tile.switch.set_active(wifi_enabled())
        self.wifi_tile.sub.set_text(wifi_current() or "Off")
        self.bt_tile.switch.set_active(bt_enabled())
        self.bt_tile.sub.set_text("On" if bt_enabled() else "Off")
        self.dnd.switch.set_active(dnd_on())
        return True

    def toggle_wifi(self, state):
        run(["nmcli", "radio", "wifi", "on" if state else "off"])

    def toggle_bt(self, state):
        run(["bluetoothctl", "power", "on" if state else "off"])

    def toggle_dnd(self, state):
        if dnd_on() != state:
            run(["swaync-client", "-d"], timeout=2)

    def show_networks(self):
        visible = not self.net_scroll.get_visible()
        self.net_scroll.set_visible(visible)
        if visible:
            self.populate_networks()

    def populate_networks(self):
        while (child := self.net_list.get_first_child()) is not None:
            self.net_list.remove(child)
        if not wifi_enabled():
            row = Gtk.ListBoxRow()
            lab = Gtk.Label(label="Wi-Fi is off", xalign=0)
            lab.add_css_class("net-idle")
            row.set_child(lab)
            self.net_list.append(row)
            return
        for net in wifi_list():
            self.net_list.append(self.network_row(net))

    def network_row(self, net):
        row = Gtk.ListBoxRow()
        row.add_css_class("net-row")
        box = Gtk.Box(spacing=10)
        glyph = ""
        if net["signal"] >= 70:
            glyph = "\U000F0928"
        elif net["signal"] >= 40:
            glyph = "\U000F0922"
        else:
            glyph = "\U000F091F"
        box.append(icon_label(glyph))
        text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1)
        name = Gtk.Label(label=net["ssid"], xalign=0)
        name.add_css_class("net-active" if net["active"] else "net-idle")
        text.append(name)
        state = "Connected" if net["active"] else f"{net['signal']}%"
        sub = Gtk.Label(label=state, xalign=0)
        sub.add_css_class("net-lock")
        text.append(sub)
        box.append(text)
        if net["secure"]:
            lock = icon_label("\U000F033E")
            lock.set_halign(Gtk.Align.END)
            lock.set_hexpand(True)
            box.append(lock)
        row.set_child(box)
        row.connect("activate", lambda _r, n=net: self.connect_network(n))
        return row

    def connect_network(self, net):
        if net["active"]:
            self.close()
            return
        if net["secure"]:
            self.ask_password(net)
        else:
            self.do_connect(net["ssid"], None)

    def ask_password(self, net):
        self._dialog_open = True
        dlg = Gtk.Window(transient_for=self, modal=True)
        dlg.set_decorated(False)
        dlg.set_default_size(300, -1)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        box.add_css_class("frame")
        dlg.set_child(box)
        lab = Gtk.Label(label=f"Password for “{net['ssid']}”", xalign=0)
        lab.add_css_class("tile-title")
        lab.set_wrap(True)
        box.append(lab)
        entry = Gtk.Entry()
        entry.set_visibility(False)
        entry.set_placeholder_text("Password")
        box.append(entry)
        ok = Gtk.Button(label="Connect")
        ok.add_css_class("pill")
        box.append(ok)

        def submit(*_a):
            pwd = entry.get_text()
            dlg.close()
            self.do_connect(net["ssid"], pwd)

        def _closed(*_a):
            self._dialog_open = False

        dlg.connect("close-request", _closed)
        ok.connect("clicked", submit)
        entry.connect("activate", submit)
        dlg.present()
        entry.grab_focus()

    def do_connect(self, ssid, password):
        cmd = ["nmcli", "device", "wifi", "connect", ssid]
        if password:
            cmd += ["password", password]
        run(cmd, timeout=25)
        self.refresh()
        if self.net_scroll.get_visible():
            self.populate_networks()

    def open_notifications(self):
        run(["swaync-client", "-t", "-sw"], timeout=2)
        self.close()

    def open_wallpaper(self):
        subprocess.Popen([os.path.expanduser(
            "~/.config/hypr/scripts/wallpaper-picker.sh")],
            start_new_session=True)
        self.close()

    def lock_screen(self):
        subprocess.Popen(["hyprlock"], start_new_session=True)
        self.close()


class App(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="org.shoyo.ControlCenter")
        GLib.set_prgname(APP_ID)
        GLib.set_application_name("cc")
        self.window = None

    def do_activate(self):
        if self.window is None:
            self.window = ControlCenter(self)
        self.window.present()

    def do_startup(self):
        Gtk.Application.do_startup(self)
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION,
        )


def main():
    if os.path.exists(PIDFILE):
        try:
            with open(PIDFILE) as fh:
                os.kill(int(fh.read().strip()), signal.SIGTERM)
            os.unlink(PIDFILE)
            return
        except Exception:
            pass
    with open(PIDFILE, "w") as fh:
        fh.write(str(os.getpid()))
    app = App()

    def cleanup(*_a):
        try:
            os.unlink(PIDFILE)
        except OSError:
            pass

    signal.signal(signal.SIGTERM, lambda *_: (cleanup(), sys.exit(0)))
    app.run([])


if __name__ == "__main__":
    main()
