import qs
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: ThemeState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    onVisibleChanged: if (visible) list.forceActiveFocus()

    MouseArea { anchors.fill: parent; onClicked: ThemeState.open = false }

    FolderListModel {
        id: themes
        folder: "file://" + ThemeState.folder
        showFiles: false
        showDirs: true
    }

    Rectangle {
        anchors.centerIn: parent
        width: 360; height: 340
        color: Theme.background
        border { width: 1; color: Theme.accent }
        MouseArea { anchors.fill: parent }

        ListView {
            id: list
            anchors { fill: parent; margins: 6 }
            clip: true
            focus: true
            model: themes
            highlightMoveDuration: 0

            Keys.onUpPressed: decrementCurrentIndex()
            Keys.onDownPressed: incrementCurrentIndex()
            Keys.onReturnPressed: if (currentItem) ThemeState.apply(currentItem.name)
            Keys.onEscapePressed: ThemeState.open = false

            delegate: Rectangle {
                id: row
                required property string fileName
                required property int index
                readonly property string name: fileName
                property var swatches: []
                width: ListView.view.width
                height: 40
                color: ListView.isCurrentItem ? Theme.hover : "transparent"

                FileView {
                    path: ThemeState.folder + "/" + row.name + "/colors.json"
                    printErrors: false
                    onLoaded: {
                        try {
                            const c = JSON.parse(text())
                            row.swatches = [c.background, c.foreground, c.accent, c.red]
                        } catch (e) { row.swatches = [] }
                    }
                }
                Text {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.name
                    color: Theme.foreground
                    font { family: Theme.font; pixelSize: Theme.fontSize }
                    textFormat: Text.PlainText
                }
                Row {
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Repeater {
                        model: row.swatches
                        Rectangle {
                            required property string modelData
                            width: 14; height: 14
                            color: modelData
                            border { width: 1; color: Theme.foreground }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = row.index
                    onClicked: ThemeState.apply(row.name)
                }
            }
        }
    }
}
