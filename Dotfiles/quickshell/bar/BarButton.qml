import qs
import QtQuick

// Square, flat button used by every module
Rectangle {
    id: root
    property alias text: label.text
    property alias textColor: label.color
    property alias textSize: label.font.pixelSize
    signal clicked()
    signal scrolled(int step)

    implicitWidth: Math.max(22, label.implicitWidth + 10)
    implicitHeight: Theme.height
    color: mouse.containsMouse ? Theme.hover : "transparent"

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.foreground
        font.family: Theme.font
        font.pixelSize: Theme.iconSize
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}
