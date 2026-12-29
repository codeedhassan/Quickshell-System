import qs
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// Full-screen transparent window, so a click outside closes the launcher
PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: LauncherState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property var apps: {
        const q = search.text.trim().toLowerCase()
        const rank = e => e.name.toLowerCase().startsWith(q) ? 0 : 1
        return [...DesktopEntries.applications.values]
            .filter(e => !e.noDisplay && (e.name + " " + e.genericName).toLowerCase().includes(q))
            .sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name))
    }

    function launch(e) {
        if (!e) return
        if (e.runInTerminal) Quickshell.execDetached(["kitty", "-e", ...e.command])
        else e.execute()
        LauncherState.open = false
    }

    onVisibleChanged: {
        if (!visible) return
        search.text = ""
        list.currentIndex = 0
        search.forceActiveFocus()
    }

    MouseArea { anchors.fill: parent; onClicked: LauncherState.open = false }

    Rectangle {
        anchors.centerIn: parent
        width: 420; height: 440
        color: Theme.background
        border { width: 1; color: Theme.accent }
        MouseArea { anchors.fill: parent }   // swallow clicks inside

        TextInput {
            id: search
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
            color: Theme.foreground
            selectionColor: Theme.accent
            font { family: Theme.font; pixelSize: 14 }
            clip: true
            onTextChanged: list.currentIndex = 0

            Text {
                visible: search.text === ""
                text: "Search apps"
                color: Theme.foreground; opacity: 0.4
                font: search.font
            }

            Keys.onEscapePressed: LauncherState.open = false
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            onAccepted: win.launch(win.apps[list.currentIndex])
        }

        Rectangle {
            id: line
            anchors { left: parent.left; right: parent.right; top: search.bottom; topMargin: 12 }
            height: 1
            color: Theme.hover
        }

        ListView {
            id: list
            anchors {
                left: parent.left; right: parent.right
                top: line.bottom; bottom: parent.bottom; margins: 6
            }
            clip: true
            model: win.apps
            highlightMoveDuration: 0

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 36
                color: ListView.isCurrentItem ? Theme.hover : "transparent"

                IconImage {
                    id: icon
                    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    implicitSize: 22
                    source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                }
                Text {
                    anchors {
                        left: icon.right; leftMargin: 12
                        right: parent.right; rightMargin: 8
                        verticalCenter: parent.verticalCenter
                    }
                    text: modelData.name
                    color: Theme.foreground
                    font { family: Theme.font; pixelSize: Theme.fontSize }
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: win.launch(modelData)
                }
            }
        }
    }
}
