import qs
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit

// Password prompt for apps that need admin rights
Scope {
    PolkitAgent { id: agent }

    PanelWindow {
        id: win
        readonly property var flow: agent.flow

        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "#99000000"
        visible: agent.isActive
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        function reset() {
            input.text = ""
            input.forceActiveFocus()
        }
        function submit() {
            if (!flow?.isResponseRequired) return
            flow.submit(input.text)
            input.text = ""
        }
        function cancel() {
            input.text = ""
            flow?.cancelAuthenticationRequest()
        }

        onVisibleChanged: reset()
        onFlowChanged: reset()

        MouseArea { anchors.fill: parent }   // a stray click must not cancel

        Rectangle {
            anchors.centerIn: parent
            width: 380
            height: content.implicitHeight + 36
            color: Theme.background
            border { width: 1; color: win.flow?.failed ? Theme.red : Theme.accent }

            Column {
                id: content
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 18 }
                spacing: 12

                Text {
                    text: "Authentication required"
                    color: Theme.foreground
                    font { family: Theme.font; pixelSize: 14; bold: true }
                }
                Text {
                    width: parent.width
                    text: win.flow?.message ?? ""
                    color: Theme.foreground; opacity: 0.75
                    font { family: Theme.font; pixelSize: 11 }
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }
                Rectangle {
                    width: parent.width
                    height: 34
                    color: Theme.hover

                    TextInput {
                        id: input
                        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: win.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        color: Theme.foreground
                        font { family: Theme.font; pixelSize: 13 }
                        clip: true
                        onAccepted: win.submit()
                        Keys.onEscapePressed: win.cancel()

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === ""
                            text: win.flow?.inputPrompt || "Password"
                            color: Theme.foreground; opacity: 0.4
                            font: input.font
                        }
                    }
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: win.flow?.supplementaryMessage
                        || (win.flow?.failed ? "Wrong password, try again" : "")
                    color: win.flow?.failed || win.flow?.supplementaryIsError
                        ? Theme.red : Theme.foreground
                    font { family: Theme.font; pixelSize: 11 }
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8

                    Repeater {
                        model: ["Cancel", "Authenticate"]
                        Rectangle {
                            required property string modelData
                            required property int index
                            width: label.implicitWidth + 24
                            height: 28
                            color: index === 1 ? Theme.accent : Theme.hover

                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: parent.modelData
                                color: parent.index === 1 ? Theme.background : Theme.foreground
                                font { family: Theme.font; pixelSize: 11 }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: parent.index === 1 ? win.submit() : win.cancel()
                            }
                        }
                    }
                }
            }
        }
    }
}
