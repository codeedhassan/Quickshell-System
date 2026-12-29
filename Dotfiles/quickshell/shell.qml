//@ pragma IconTheme Papirus-Dark
import Quickshell
import qs.launcher
import qs.menu
import qs.youtube
import qs.prayer
import qs.themes
import qs.polkit
import qs.clipboard
import qs.wallpaper
import qs.bar
import qs.notifications

ShellRoot {
    // one bar per monitor
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Variants {
        model: Quickshell.screens
        Background {}
    }

    Switcher {}
    Launcher {}
    AppMenu {}
    Downloader {}
    Menu {}
    Manager {}
    ThemePicker {}
    Agent {}
    Popups {}
    Center {}
}
