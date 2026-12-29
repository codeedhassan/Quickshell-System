import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitWidth: 340
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"
    visible: Notifs.popups.length > 0 && !Notifs.centerOpen
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: column
        width: parent.width
        spacing: 6

        Repeater {
            model: ScriptModel { values: Notifs.popups }

            Card {
                id: popup
                required property var modelData
                entry: modelData
                width: column.width

                Timer {
                    interval: 2000
                    running: !popup.hovered && !popup.entry?.critical   // hover or critical keeps it open
                    onTriggered: Notifs.hidePopup(popup.entry)
                }
            }
        }
    }
}
