pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    function toggle() { open = !open }

    // lets a Hyprland keybind run: qs ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle() }
    }
}
