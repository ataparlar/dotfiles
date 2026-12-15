#!/usr/bin/env python3
import os
import signal
import subprocess
import urllib.request
from pathlib import Path

import gi
gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GdkPixbuf, GLib, Gtk, GtkLayerShell  # noqa: E402

PID_FILE = Path("/tmp/waybar-media-popup.pid")
ART_CACHE = Path("/tmp/waybar-media-art")


def run_playerctl(*args: str) -> str:
    try:
        return subprocess.check_output(
            ["playerctl", *args], stderr=subprocess.DEVNULL, text=True
        ).strip()
    except Exception:
        return ""


def fmt_time(seconds: float) -> str:
    s = max(0, int(seconds))
    return f"{s // 60:02d}:{s % 60:02d}"


class MediaPopup(Gtk.Window):
    def __init__(self) -> None:
        super().__init__(type=Gtk.WindowType.TOPLEVEL)
        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.TOP, True)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.RIGHT, True)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.TOP, 8)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.RIGHT, 110)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.ON_DEMAND)

        self.set_decorated(False)
        self.set_resizable(False)
        self.set_app_paintable(True)
        screen = self.get_screen()
        visual = screen.get_rgba_visual()
        if visual:
            self.set_visual(visual)

        self.connect("key-press-event", self._on_key)
        self.add_events(Gdk.EventMask.ENTER_NOTIFY_MASK | Gdk.EventMask.LEAVE_NOTIFY_MASK)
        self.connect("enter-notify-event", self._on_enter)
        self.connect("leave-notify-event", self._on_leave)

        self._seeking = False
        self._leave_timer = 0
        self._last_art = ""
        self._duration = 0.0

        self._apply_css()
        self._build_ui()
        self._refresh()
        GLib.timeout_add(1000, self._refresh)

    def _apply_css(self) -> None:
        css = b"""
        window, .card {
            background-color: rgba(44, 44, 46, 0.94);
            border-radius: 14px;
            border: 1px solid rgba(255, 255, 255, 0.10);
            color: #e6e6e6;
        }
        .player-label {
            font-size: 13px;
            font-weight: 500;
            color: #e6e6e6;
        }
        separator.header-sep {
            background-color: rgba(255, 255, 255, 0.12);
            min-height: 1px;
        }
        .title-label {
            font-size: 16px;
            font-weight: 700;
            color: #ffffff;
        }
        .artist-label {
            font-size: 12px;
            color: #b0b0b0;
        }
        .time-label {
            font-size: 11px;
            color: #c8c8c8;
        }
        scale trough {
            min-height: 4px;
            border-radius: 2px;
            background-color: rgba(255, 255, 255, 0.22);
        }
        scale highlight {
            border-radius: 2px;
            background-color: #6ea8fe;
        }
        scale slider {
            min-width: 14px;
            min-height: 14px;
            border-radius: 7px;
            background-color: #ffffff;
            border: none;
        }
        button.ctrl {
            background: transparent;
            border: none;
            border-radius: 8px;
            padding: 6px 10px;
            color: #e6e6e6;
            font-family: "JetBrainsMono Nerd Font", sans-serif;
            font-size: 16px;
        }
        button.ctrl:hover {
            background-color: rgba(255, 255, 255, 0.10);
            color: #ffffff;
        }
        button.play-btn {
            font-size: 18px;
            color: #ffffff;
        }
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css)
        Gtk.StyleContext.add_provider_for_screen(
            Gdk.Screen.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

    def _build_ui(self) -> None:
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        box.get_style_context().add_class("card")
        box.set_margin_top(14)
        box.set_margin_bottom(14)
        box.set_margin_start(16)
        box.set_margin_end(16)
        box.set_size_request(260, -1)

        self.player_lbl = Gtk.Label(label="No Player")
        self.player_lbl.get_style_context().add_class("player-label")
        box.pack_start(self.player_lbl, False, False, 0)

        sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep.get_style_context().add_class("header-sep")
        box.pack_start(sep, False, False, 0)

        self.art_img = Gtk.Image()
        self.art_img.set_size_request(220, 220)
        box.pack_start(self.art_img, False, False, 2)

        self.title_lbl = Gtk.Label(label="Nothing Playing")
        self.title_lbl.get_style_context().add_class("title-label")
        self.title_lbl.set_halign(Gtk.Align.CENTER)
        self.title_lbl.set_justify(Gtk.Justification.CENTER)
        self.title_lbl.set_ellipsize(3)
        self.title_lbl.set_max_width_chars(24)
        box.pack_start(self.title_lbl, False, False, 0)

        self.artist_lbl = Gtk.Label(label="")
        self.artist_lbl.get_style_context().add_class("artist-label")
        self.artist_lbl.set_halign(Gtk.Align.CENTER)
        self.artist_lbl.set_justify(Gtk.Justification.CENTER)
        self.artist_lbl.set_ellipsize(3)
        self.artist_lbl.set_max_width_chars(28)
        box.pack_start(self.artist_lbl, False, False, 0)

        time_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)
        self.pos_lbl = Gtk.Label(label="00:00")
        self.pos_lbl.get_style_context().add_class("time-label")
        self.dur_lbl = Gtk.Label(label="00:00")
        self.dur_lbl.get_style_context().add_class("time-label")
        time_row.pack_start(self.pos_lbl, False, False, 0)
        time_row.pack_end(self.dur_lbl, False, False, 0)
        box.pack_start(time_row, False, False, 0)

        self.slider = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
        self.slider.set_draw_value(False)
        self.slider.connect("button-press-event", self._on_seek_start)
        self.slider.connect("button-release-event", self._on_seek_end)
        box.pack_start(self.slider, False, False, 0)

        ctrls = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)

        self.loop_btn = self._mk_btn("󰑖", lambda: run_playerctl("loop", "Playlist" if run_playerctl("loop") == "None" else "None"))
        mid_ctrls = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        prev_btn = self._mk_btn("󰒮", lambda: (run_playerctl("previous"), GLib.timeout_add(200, self._refresh)))
        self.play_btn = self._mk_btn("󰐊", lambda: (run_playerctl("play-pause"), GLib.timeout_add(150, self._refresh)))
        self.play_btn.get_style_context().add_class("play-btn")
        next_btn = self._mk_btn("󰒭", lambda: (run_playerctl("next"), GLib.timeout_add(200, self._refresh)))
        for b in (prev_btn, self.play_btn, next_btn):
            mid_ctrls.pack_start(b, False, False, 0)

        self.shuf_btn = self._mk_btn("󰒝", lambda: run_playerctl("shuffle", "Toggle"))

        ctrls.pack_start(self.loop_btn, False, False, 0)
        ctrls.set_center_widget(mid_ctrls)
        ctrls.pack_end(self.shuf_btn, False, False, 0)
        box.pack_start(ctrls, False, False, 0)

        self.add(box)

    def _mk_btn(self, label: str, cb) -> Gtk.Button:
        b = Gtk.Button(label=label)
        b.get_style_context().add_class("ctrl")
        b.connect("clicked", lambda *_: cb())
        return b

    def _on_seek_start(self, *_):
        self._seeking = True
        return False

    def _on_seek_end(self, *_):
        self._seeking = False
        if self._duration > 0:
            run_playerctl("position", str(int(self.slider.get_value())))
        return False

    def _on_key(self, _w, ev):
        if ev.keyval == Gdk.KEY_Escape:
            Gtk.main_quit()

    def _on_enter(self, *_):
        if self._leave_timer:
            GLib.source_remove(self._leave_timer)
            self._leave_timer = 0
        return False

    def _on_leave(self, _w, ev):
        if ev.detail == Gdk.NotifyType.INFERIOR:
            return False
        if self._leave_timer:
            GLib.source_remove(self._leave_timer)
        self._leave_timer = GLib.timeout_add(350, lambda: (Gtk.main_quit(), False)[1])
        return False

    def _load_art(self, url: str) -> None:
        if url == self._last_art:
            return
        self._last_art = url
        if not url:
            self.art_img.clear()
            return
        try:
            if url.startswith("file://"):
                path = url[7:]
            else:
                urllib.request.urlretrieve(url, ART_CACHE)
                path = str(ART_CACHE)
            pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 220, 220, True)
            self.art_img.set_from_pixbuf(pb)
        except Exception:
            self.art_img.clear()

    def _refresh(self) -> bool:
        status = run_playerctl("status")
        if not status:
            self.player_lbl.set_text("No Active Player")
            self.title_lbl.set_text("Nothing Playing")
            self.artist_lbl.set_text("")
            self.play_btn.set_label("󰐊")
            return True

        player = run_playerctl("-l").splitlines()[0].split(".")[0].capitalize()
        title = run_playerctl("metadata", "xesam:title") or "Unknown Title"
        artist = run_playerctl("metadata", "xesam:artist") or ""
        art_url = run_playerctl("metadata", "mpris:artUrl")

        self.player_lbl.set_text(f"󰎈  {player}")
        self.title_lbl.set_text(title)
        self.artist_lbl.set_text(artist)
        self.play_btn.set_label("󰏤" if status == "Playing" else "󰐊")
        self._load_art(art_url)

        try:
            length_us = float(run_playerctl("metadata", "mpris:length") or 0)
            self._duration = length_us / 1_000_000.0
            pos = float(run_playerctl("position") or 0)
            self.pos_lbl.set_text(fmt_time(pos))
            self.dur_lbl.set_text(fmt_time(self._duration))
            if not self._seeking and self._duration > 0:
                self.slider.set_range(0, self._duration)
                self.slider.set_value(min(pos, self._duration))
        except Exception:
            pass

        return True


def toggle_existing() -> bool:
    if PID_FILE.exists():
        try:
            pid = int(PID_FILE.read_text().strip())
            os.kill(pid, signal.SIGTERM)
            PID_FILE.unlink(missing_ok=True)
            return True
        except Exception:
            PID_FILE.unlink(missing_ok=True)
    return False


if __name__ == "__main__":
    if toggle_existing():
        raise SystemExit(0)
    PID_FILE.write_text(str(os.getpid()))
    try:
        win = MediaPopup()
        win.show_all()
        Gtk.main()
    finally:
        PID_FILE.unlink(missing_ok=True)
