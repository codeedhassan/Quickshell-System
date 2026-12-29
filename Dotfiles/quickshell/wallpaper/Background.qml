import qs
import QtQuick
import Quickshell
import Quickshell.Wayland

// Draws the wallpaper behind everything
PanelWindow {
    id: win
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background

    Image {
        anchors.fill: parent
        source: WallpaperState.current
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(win.width, win.height)
        asynchronous: true
        retainWhileLoading: true
    }
}
