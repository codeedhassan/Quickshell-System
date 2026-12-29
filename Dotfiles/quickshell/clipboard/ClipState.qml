pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    property var items: []   // { id, text, image }
    readonly property string cache: Quickshell.env("XDG_RUNTIME_DIR") + "/qs-clip"

    function toggle() { open = !open }
    function refresh() { lister.running = true }

    function run(script, id) {
        Quickshell.execDetached(["sh", "-c", script, "sh", id ?? ""])
    }
    function copy(item) {
        run("printf '%s\\t' \"$1\" | cliphist decode | wl-copy", item.id)
        open = false
    }
    function remove(item) {
        items = items.filter(i => i.id !== item.id)
        run("printf '%s\\t' \"$1\" | cliphist delete", item.id)
    }
    function wipe() { items = []; run("cliphist wipe") }

    onOpenChanged: {
        if (open) refresh()
        else Quickshell.execDetached(["rm", "-rf", cache])
    }

    // record everything that gets copied
    Process { running: true; command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"] }
    Process { running: true; command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"] }

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(l => l).slice(0, 100).map(l => {
                const tab = l.indexOf("\t")
                const body = l.slice(tab + 1)
                return {
                    id: l.slice(0, tab),
                    text: body,
                    image: /^\[\[ binary data .* (png|jpe?g|webp|bmp|gif) /.test(body)
                }
            })
        }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.toggle() }
    }
}
