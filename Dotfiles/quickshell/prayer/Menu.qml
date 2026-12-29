import qs
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    anchors { top: true; left: true }
        implicitWidth: 320
    implicitHeight: column.implicitHeight + 24
    color: Theme.background
    visible: PrayerState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border { width: 1; color: Theme.accent }
    }

    Column {
        id: column
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 4

        Text {
            text: "Prayer times"
            color: Theme.foreground
            font { family: Theme.font; pixelSize: 13; bold: true }
        }
        Repeater {
            model: 5   // fixed count, so typing survives the minute tick
            Line {
                required property int index
                readonly property var prayer: PrayerState.prayers[index]
                width: column.width
                name: prayer.name
                info: PrayerState.left(prayer.at) + (prayer.edited ? " · set" : "")
                time: PrayerState.format(prayer.at)
                highlight: prayer.name === PrayerState.next
                editable: true
                onEdited: value => PrayerState.setPrayer(prayer.name, value)
            }
        }
        Rectangle { width: parent.width; height: 1; color: Theme.hover }

        Repeater {
            model: PrayerState.alarms
            Line {
                required property var modelData
                required property int index
                width: column.width
                name: modelData.name
                info: PrayerState.left(modelData.at)
                time: PrayerState.format(modelData.at)

                Text {
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: "✕"
                    color: Theme.red
                    font.pixelSize: 11
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PrayerState.remove(parent.parent.index)
                    }
                }
            }
        }

        Text {
            text: "New alarm"
            color: Theme.foreground; opacity: 0.55
            font { family: Theme.font; pixelSize: 10 }
        }
        Row {
            spacing: 4
            Entry { id: time; width: 90; placeholder: "5:30 pm"; onAccepted: form.submit() }
            Entry { id: label; width: column.width - 94; placeholder: "Name"; onAccepted: form.submit() }
        }
        Row {
            id: form
            spacing: 4
            property bool bad: false
            function submit() {
                bad = !PrayerState.add(time.text, label.text, sound.text)
                if (!bad) time.text = label.text = sound.text = ""
            }
            Entry { id: sound; width: column.width - 64; placeholder: "adan.mp3"; onAccepted: form.submit() }
            Rectangle {
                width: 60; height: 28
                color: form.bad ? Theme.red : Theme.accent
                Text {
                    anchors.centerIn: parent
                    text: "Add"
                    color: Theme.background
                    font { family: Theme.font; pixelSize: 11; bold: true }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: form.submit()
                }
            }
        }
        Rectangle {
            visible: PrayerState.playing
            width: parent.width; height: 28
            color: Theme.red
            Text {
                anchors.centerIn: parent
                text: "Stop sound"
                color: Theme.background
                font { family: Theme.font; pixelSize: 11; bold: true }
            }
            MouseArea { anchors.fill: parent; onClicked: PrayerState.stop() }
        }
    }
}
