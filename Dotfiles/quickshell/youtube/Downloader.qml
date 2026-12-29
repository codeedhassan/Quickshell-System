import qs
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: YtState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    onVisibleChanged: if (visible) url.forceActiveFocus()

    property int quality: 720   // 0 = audio only
    function start() { YtState.download(url.text, quality) }

    MouseArea { anchors.fill: parent; onClicked: YtState.open = false }

    Rectangle {
        anchors.centerIn: parent
        width: 420
        height: column.implicitHeight + 24
        color: Theme.background
        border { width: 1; color: Theme.hover }
        MouseArea { anchors.fill: parent }

        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 10

            TextInput {
                id: url
                width: parent.width; height: 28
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.foreground
                selectionColor: Theme.accent
                font { family: Theme.font; pixelSize: 13 }
                clip: true
                onAccepted: win.start()
                Keys.onEscapePressed: YtState.open = false
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: url.text === ""
                    text: "Paste a YouTube link"
                    color: Theme.foreground; opacity: 0.35
                    font: url.font
                }
            }
            Rectangle {   // doubles as the progress bar
                width: parent.width; height: 1
                color: Theme.hover
                Rectangle {
                    width: parent.width * YtState.progress; height: 1
                    color: Theme.accent
                }
            }
            Item {
                width: parent.width; height: 24

                Row {
                    spacing: 16
                    Repeater {
                        model: [1080, 720, 480, 0]
                        Text {
                            required property int modelData
                            height: 24
                            verticalAlignment: Text.AlignVCenter
                            text: modelData === 0 ? "MP3" : modelData + "p"
                            color: win.quality === modelData ? Theme.accent : Theme.foreground
                            opacity: win.quality === modelData ? 1 : 0.45
                            font { family: Theme.font; pixelSize: 11 }
                            MouseArea {
                                anchors.fill: parent; anchors.margins: -4
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.quality = parent.modelData
                            }
                        }
                    }
                }
                Rectangle {
                    anchors.right: parent.right
                    width: action.implicitWidth + 24; height: 24
                    color: YtState.busy ? Theme.hover : Theme.accent
                    Text {
                        id: action
                        anchors.centerIn: parent
                        text: YtState.busy ? "Cancel" : "Download"
                        color: YtState.busy ? Theme.foreground : Theme.background
                        font { family: Theme.font; pixelSize: 11; bold: true }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: YtState.busy ? YtState.cancel() : win.start()
                    }
                }
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: YtState.status
                color: Theme.foreground; opacity: 0.55
                font { family: Theme.font; pixelSize: 10 }
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }
    }
}
