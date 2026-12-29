# Nautilus extension: re-reads the theme CSS whenever it changes
import os
from gi.repository import Gdk, Gio, GLib, GObject, Gtk, Nautilus

PATH = os.path.expanduser("~/.cache/theme/gtk.css")
provider = Gtk.CssProvider()
monitor = None


def log(text):
    print("theme-reload:", text, flush=True)


def reload():
    if os.path.exists(PATH):
        provider.load_from_path(PATH)
        log("colors loaded")
    return False


def changed(_monitor, file, other, _event):
    # apply.sh renames a temp file over gtk.css, so check both names
    if PATH in (file.get_path(), other.get_path() if other else None):
        GLib.timeout_add(100, reload)


def start():
    global monitor
    display = Gdk.Display.get_default()
    # one step above ~/.config/gtk-4.0/gtk.css, which GTK reads only once
    Gtk.StyleContext.add_provider_for_display(
        display, provider, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)
    # watch the folder: it survives the file being replaced
    os.makedirs(os.path.dirname(PATH), exist_ok=True)
    monitor = Gio.File.new_for_path(os.path.dirname(PATH)).monitor_directory(
        Gio.FileMonitorFlags.WATCH_MOVES, None)
    monitor.connect("changed", changed)
    log("watching " + PATH)
    reload()
    return False


GLib.idle_add(start)


class ThemeReload(GObject.GObject, Nautilus.MenuProvider):
    def get_file_items(self, *args):
        return []
