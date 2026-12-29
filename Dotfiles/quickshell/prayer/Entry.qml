import qs
import QtQuick

Rectangle {
    property alias placeholder: hint.text
    property alias text: input.text
    signal accepted()
    height: 28
    color: Theme.hover

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.foreground
        font { family: Theme.font; pixelSize: 11 }
        clip: true
        activeFocusOnTab: true
        onAccepted: parent.accepted()
        Keys.onEscapePressed: PrayerState.open = false
    }
    Text {
        id: hint
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text === ""
        color: Theme.foreground; opacity: 0.4
        font: input.font
    }
}
