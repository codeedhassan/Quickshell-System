pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    function toggle() { open = !open }

    IpcHandler {
        target: "menu"
        function toggle(): void { root.toggle() }
    }
}
