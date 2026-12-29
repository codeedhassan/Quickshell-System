import qs
import QtQuick
import Quickshell

PanelWindow {
    property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.height
    color: Theme.background

    Workspaces {
        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
    }
    Clock { anchors.centerIn: parent }
    Status {
        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
    }
}
