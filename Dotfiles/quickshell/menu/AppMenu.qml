import qs
import qs.youtube
import qs.launcher
import qs.wallpaper
import qs.themes
import qs.clipboard
import qs.prayer
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: MenuState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    onVisibleChanged: if (visible) { list.currentIndex = 0; list.forceActiveFocus() }

    function run(i) {
        MenuState.open = false
        const targets = [YtState, LauncherState, WallpaperState, ThemeState, ClipState, PrayerState]
        targets[i].toggle()
    }

    MouseArea { anchors.fill: parent; onClicked: MenuState.open = false }

    Rectangle {
        y: Theme.height
        width: 220
        height: list.contentHeight + 12
        color: Theme.background
        border { width: 1; color: Theme.accent }

        ListView {
            id: list
            anchors { fill: parent; margins: 6 }
            focus: true
            interactive: false
            highlightMoveDuration: 0
            model: ["YouTube downloader", "Apps", "Wallpapers", "Themes", "Clipboard", "Prayer times"]

            Keys.onUpPressed: decrementCurrentIndex()
            Keys.onDownPressed: incrementCurrentIndex()
            Keys.onReturnPressed: run(currentIndex)
            Keys.onEscapePressed: MenuState.open = false

            delegate: Rectangle {
                required property string modelData
                required property int index
                width: ListView.view.width
                height: 32
                color: ListView.isCurrentItem ? Theme.hover : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData
                    color: Theme.foreground
                    font { family: Theme.font; pixelSize: Theme.fontSize }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = parent.index
                    onClicked: run(parent.index)
                }
            }
        }
    }
}
