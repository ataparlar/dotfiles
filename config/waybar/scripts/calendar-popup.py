#!/usr/bin/env python3
import datetime
import locale
import os
import signal
from pathlib import Path

try:
    locale.setlocale(locale.LC_TIME, "en_GB.UTF-8")
except locale.Error:
    pass

import gi
gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GLib, Gtk, GtkLayerShell  # noqa: E402

PID_FILE = Path("/tmp/waybar-calendar-popup.pid")


class CalendarPopup(Gtk.Window):
    def __init__(self) -> None:
        super().__init__(type=Gtk.WindowType.TOPLEVEL)
        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.TOP, True)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.TOP, 8)
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.ON_DEMAND)

        self.set_decorated(False)
        self.set_resizable(False)
        self.set_app_paintable(True)
        visual = self.get_screen().get_rgba_visual()
        if visual:
            self.set_visual(visual)

        self.connect("key-press-event", self._on_key)
        self.add_events(Gdk.EventMask.ENTER_NOTIFY_MASK | Gdk.EventMask.LEAVE_NOTIFY_MASK)
        self.connect("enter-notify-event", self._on_enter)
        self.connect("leave-notify-event", self._on_leave)
        self._leave_timer = 0

        self._apply_css()
        self._build_ui()

    def _apply_css(self) -> None:
        css = b"""
        window, .cal-card {
            background-color: rgba(28, 34, 31, 0.95);
            border-radius: 16px;
            border: 1px solid rgba(148, 201, 178, 0.28);
            color: #e6ece9;
        }
        .date-header {
            font-size: 16px;
            font-weight: 700;
            color: #ffffff;
        }
        .sub-header {
            font-size: 12px;
            color: #94c9b2;
        }
        calendar {
            background-color: transparent;
            color: #e6ece9;
            border: none;
            font-size: 13px;
            padding: 4px;
        }
        calendar.header {
            background-color: transparent;
            color: #94c9b2;
            font-weight: 700;
            border: none;
        }
        calendar.button {
            color: #94c9b2;
            border-radius: 8px;
        }
        calendar.button:hover {
            background-color: rgba(148, 201, 178, 0.18);
            color: #ffffff;
        }
        calendar:selected {
            background-color: #94c9b2;
            color: #141816;
            border-radius: 8px;
            font-weight: 700;
        }
        calendar:indeterminate {
            color: rgba(230, 236, 233, 0.30);
        }
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css)
        Gtk.StyleContext.add_provider_for_screen(
            Gdk.Screen.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

    def _build_ui(self) -> None:
        now = datetime.datetime.now()
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        box.get_style_context().add_class("cal-card")
        box.set_margin_top(0)
        box.set_margin_bottom(14)
        box.set_margin_start(16)
        box.set_margin_end(16)

        hdr = Gtk.Label(label=now.strftime("%A, %d %B %Y"))
        hdr.get_style_context().add_class("date-header")
        hdr.set_halign(Gtk.Align.CENTER)
        hdr.set_margin_top(16)
        box.pack_start(hdr, False, False, 0)

        sub = Gtk.Label(label=now.strftime("%H:%M"))
        sub.get_style_context().add_class("sub-header")
        sub.set_halign(Gtk.Align.CENTER)
        box.pack_start(sub, False, False, 0)

        cal = Gtk.Calendar()
        cal.set_display_options(
            Gtk.CalendarDisplayOptions.SHOW_HEADING
            | Gtk.CalendarDisplayOptions.SHOW_DAY_NAMES
        )
        box.pack_start(cal, False, False, 0)
        self.add(box)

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
        win = CalendarPopup()
        win.show_all()
        Gtk.main()
    finally:
        PID_FILE.unlink(missing_ok=True)
