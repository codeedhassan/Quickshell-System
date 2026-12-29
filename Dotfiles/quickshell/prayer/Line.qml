import qs
import QtQuick

// one row: name, time left, time
Rectangle {
    property string name
    property string info
    property string time
    property bool highlight
    property bool editable
    property bool editing: false
    signal edited(string value)
    height: 32
    color: highlight ? Theme.hover : "transparent"

    Rectangle { width: 2; height: parent.height; color: Theme.accent; visible: parent.highlight }
    Text {
        x: 10; width: 110
        anchors.verticalCenter: parent.verticalCenter
        text: parent.name
        color: Theme.foreground
        font { family: Theme.font; pixelSize: 12; bold: parent.highlight }
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    Text {
        x: 126
        anchors.verticalCenter: parent.verticalCenter
        text: parent.info
        color: Theme.foreground; opacity: 0.55
        font { family: Theme.font; pixelSize: 10 }
    }
    Text {
        anchors { right: parent.right; rightMargin: 28; verticalCenter: parent.verticalCenter }
        text: parent.time
        color: Theme.accent
        font { family: Theme.font; pixelSize: 12 }
        visible: !parent.editing

        MouseArea {
            anchors.fill: parent; anchors.margins: -6
            enabled: parent.parent.editable
            cursorShape: enabled ? Qt.IBeamCursor : Qt.ArrowCursor
            onClicked: {
                field.text = parent.text
                parent.parent.editing = true
                field.forceActiveFocus()
                field.selectAll()
            }
        }
    }
    TextInput {   // Enter saves, Esc cancels, empty resets
        id: field
        anchors { right: parent.right; rightMargin: 28; verticalCenter: parent.verticalCenter }
        width: 80
        visible: parent.editing
        horizontalAlignment: TextInput.AlignRight
        color: Theme.foreground
        selectionColor: Theme.accent
        font { family: Theme.font; pixelSize: 12 }
        onAccepted: { parent.editing = false; parent.edited(text) }
        Keys.onEscapePressed: parent.editing = false
    }
}
