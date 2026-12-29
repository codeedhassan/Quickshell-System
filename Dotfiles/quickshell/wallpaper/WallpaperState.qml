pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    // change this line if your wallpapers live somewhere else
    readonly property string folder: Quickshell.env("HOME") + "/Pics/Wallpapers"
    property bool open: false
    property string current: ""

    function toggle() { open = !open }

    function set(url) {
        current = url
        store.setText(url)   // remembered after restart
    }

    FileView {
        id: store
        path: Quickshell.statePath("wallpaper")
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: current = store.text().trim()

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { root.toggle() }
    }
}
