import qs
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: ClipState.open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property var current: ClipState.items[list.currentIndex] ?? null
    property string shownId: ""
    property string fullText: ""
    property string picture: ""

    // decode the selected entry for the preview pane
    function preview() {
        if (decoder.running) return
        const item = current
        shownId = item?.id ?? ""
        fullText = ""; picture = ""
        if (!item) return
        const file = ClipState.cache + "/" + item.id
        decoder.image = item.image
        decoder.file = file
        decoder.command = ["sh", "-c", item.image
            ? "mkdir -p \"$2\" && printf '%s\\t' \"$1\" | cliphist decode > \"$3\""
            : "printf '%s\\t' \"$1\" | cliphist decode | head -c 4000",
            "sh", item.id, ClipState.cache, file]
        decoder.running = true
    }
    onCurrentChanged: preview()
    onVisibleChanged: if (visible) { list.currentIndex = 0; list.forceActiveFocus() }

    Process {
        id: decoder
        property bool image
        property string file
        stdout: StdioCollector { id: out }
        onExited: {
            if (win.shownId !== (win.current?.id ?? "")) Qt.callLater(win.preview)
            else if (image) win.picture = "file://" + file
            else win.fullText = out.text
        }
    }

    MouseArea { anchors.fill: parent; onClicked: ClipState.open = false }

    Rectangle {
        anchors.centerIn: parent
        width: 680; height: 420
        color: Theme.background
        border { width: 1; color: Theme.accent }
        MouseArea { anchors.fill: parent }

        ListView {
            id: list
            x: 6; y: 6
            width: 300; height: parent.height - 12
            clip: true
            focus: true
            model: ClipState.items
            highlightMoveDuration: 0

            Keys.onUpPressed: decrementCurrentIndex()
            Keys.onDownPressed: incrementCurrentIndex()
            Keys.onReturnPressed: if (win.current) ClipState.copy(win.current)
            Keys.onEscapePressed: ClipState.open = false
            Keys.onDeletePressed: e => {
                if (e.modifiers & Qt.ShiftModifier) ClipState.wipe()
                else if (win.current) {
                    const i = currentIndex
                    ClipState.remove(win.current)
                    currentIndex = Math.min(i, count - 1)
                }
            }

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 32
                color: ListView.isCurrentItem ? Theme.hover : "transparent"

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: Theme.icon(modelData.image ? 0xf02e9 : 0xf09a8)
                    color: Theme.accent
                    font { family: Theme.font; pixelSize: 14 }
                }
                Text {
                    anchors { left: parent.left; leftMargin: 34; right: parent.right; rightMargin: 8
                              verticalCenter: parent.verticalCenter }
                    text: modelData.image ? "Image" : modelData.text
                    color: Theme.foreground
                    font { family: Theme.font; pixelSize: Theme.fontSize }
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: ClipState.copy(modelData)
                }
            }
        }

        Rectangle { x: 312; width: 1; height: parent.height; color: Theme.hover }

        Item {
            x: 325; y: 12
            width: parent.width - 337; height: parent.height - 24
            clip: true

            Image {
                anchors.fill: parent
                source: win.picture
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(686, 792)
                asynchronous: true
                cache: false
            }
            Text {
                width: parent.width
                text: ClipState.items.length === 0 ? "Clipboard is empty" : win.fullText
                color: Theme.foreground
                font { family: Theme.font; pixelSize: 11 }
                wrapMode: Text.WrapAnywhere
                textFormat: Text.PlainText
            }
        }
    }
}
