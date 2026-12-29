pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    readonly property string folder: Quickshell.env("HOME") + "/Themes"

    function toggle() { open = !open }
    function apply(name) {
        Quickshell.execDetached(["bash", Quickshell.shellPath("themes/apply.sh"), name])
        open = false
    }

    IpcHandler {
        target: "theme"
        function toggle(): void { root.toggle() }
        function set(name: string): void { root.apply(name) }
    }
}
