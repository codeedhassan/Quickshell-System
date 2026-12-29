import qs
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: Theme.height            // slides out from under the bar
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: WallpaperState.open || panel.y > -panel.height
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WallpaperState.open
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea { anchors.fill: parent; onClicked: WallpaperState.open = false }

    FolderListModel {
        id: files
        folder: "file://" + WallpaperState.folder
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        caseSensitive: false
        showDirs: false
    }

    Connections {
        target: WallpaperState
        function onOpenChanged() {
            if (WallpaperState.open) list.forceActiveFocus()
        }
    }

    Rectangle {
        id: panel
        width: parent.width
        height: 106
        y: WallpaperState.open ? 0 : -height
        color: Theme.background
        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }   // clicks on the panel keep it open

        ListView {
            id: list
            anchors { fill: parent; margins: 10 }
            orientation: ListView.Horizontal
            spacing: 8
            clip: true
            focus: true
            model: files
            highlightMoveDuration: 150
            boundsBehavior: Flickable.StopAtBounds

            function apply() {
                if (currentItem) WallpaperState.set(currentItem.url)
            }

            Keys.onLeftPressed: decrementCurrentIndex()
            Keys.onRightPressed: incrementCurrentIndex()
            Keys.onReturnPressed: apply()
            Keys.onEscapePressed: WallpaperState.open = false

            WheelHandler {
                onWheel: e => e.angleDelta.y > 0
                    ? list.decrementCurrentIndex() : list.incrementCurrentIndex()
            }

            delegate: Item {
                required property url fileUrl
                required property int index
                readonly property string url: fileUrl.toString()
                width: 150
                height: ListView.view.height

                Image {
                    anchors.fill: parent
                    source: parent.url
                    sourceSize: Qt.size(300, 172)   // small thumbnails save RAM
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    clip: true
                    opacity: parent.ListView.isCurrentItem ? 1 : 0.55
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border { width: 2; color: Theme.accent }
                    visible: parent.ListView.isCurrentItem
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { list.currentIndex = index; list.apply() }
                }
            }
        }
    }
}
