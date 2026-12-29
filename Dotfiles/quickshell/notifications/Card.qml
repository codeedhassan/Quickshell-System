import qs
import QtQuick
import Quickshell

Rectangle {
    id: card
    required property var entry
    readonly property alias hovered: mouse.containsMouse
    readonly property string picture: !entry ? ""
        : entry.image || (entry.appIcon.startsWith("/") || entry.appIcon.startsWith("file:")
            ? entry.appIcon : Quickshell.iconPath(entry.appIcon, true))

    implicitHeight: Math.max(texts.implicitHeight, picture ? 36 : 0) + 20
    color: mouse.containsMouse ? Theme.hover : Theme.background
    border.width: 1
    border.color: entry?.critical ? Theme.red : Theme.accent

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? Notifs.remove(card.entry) : Notifs.open(card.entry)
    }

    Image {
        id: pic
        x: 10; y: 10
        width: card.picture ? 36 : 0; height: 36
        source: card.picture
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(72, 72)
    }

    Column {
        id: texts
        anchors {
            left: pic.right; leftMargin: card.picture ? 10 : 0
            right: parent.right; rightMargin: 10
            top: parent.top; topMargin: 10
        }
        spacing: 3

        Text {
            width: parent.width
            text: (card.entry?.app ?? "") + "  " + (card.entry?.time ?? "")
            color: Theme.foreground; opacity: 0.55
            font { family: Theme.font; pixelSize: 10 }
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
        Text {
            width: parent.width
            text: card.entry?.summary ?? ""
            color: Theme.foreground
            font { family: Theme.font; pixelSize: Theme.fontSize; bold: true }
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: card.entry?.body ?? ""
            color: Theme.foreground
            font { family: Theme.font; pixelSize: 11 }
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }
    }
}
