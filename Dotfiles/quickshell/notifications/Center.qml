import qs
import QtQuick
import Quickshell

PanelWindow {
    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitWidth: 360
    implicitHeight: 440
    color: "transparent"
    visible: Notifs.centerOpen

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border { width: 1; color: Theme.accent }

        Text {
            x: 12; y: 10
            text: "Notifications"
            color: Theme.foreground
            font { family: Theme.font; pixelSize: 13; bold: true }
        }
        Text {
            anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 11 }
            visible: Notifs.history.length > 0
            text: "Clear all"
            color: Theme.accent
            font { family: Theme.font; pixelSize: 11 }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clear()
            }
        }
        Text {
            anchors.centerIn: parent
            visible: Notifs.history.length === 0
            text: "No notifications"
            color: Theme.foreground; opacity: 0.5
            font { family: Theme.font; pixelSize: Theme.fontSize }
        }
        ListView {
            anchors { fill: parent; margins: 8; topMargin: 36 }
            clip: true
            spacing: 6
            model: ScriptModel { values: Notifs.history }
            delegate: Card {
                required property var modelData
                entry: modelData
                width: ListView.view.width
            }
        }
    }
}
