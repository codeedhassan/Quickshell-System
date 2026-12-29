pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Sizes live here; colours come from the active theme in ~/Themes.
Singleton {
    readonly property color background: theme.background
    readonly property color foreground: theme.foreground
    readonly property color accent: theme.accent
    readonly property color red: theme.red
    readonly property color hover: theme.hover
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int iconSize: 13
    readonly property int height: 26

    // colours written by themes/apply.sh, reloaded live
    FileView {
        path: Quickshell.env("HOME") + "/.cache/theme/colors.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()

        JsonAdapter {
            id: theme
            property string background: "#1a1b26"
            property string foreground: "#cdd6f4"
            property string accent: "#7aa2f7"
            property string red: "#f7768e"
            property string hover: "#292e42"
        }
    }

    function icon(code) { return String.fromCodePoint(code) }
}
