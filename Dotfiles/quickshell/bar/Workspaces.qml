import qs
import qs.menu
import QtQuick
import Quickshell.Hyprland

Row {
    // 1-5 always shown, higher ones appear when in use
    readonly property var ids: {
        const list = [1, 2, 3, 4, 5]
        for (const ws of Hyprland.workspaces.values)
            if (ws.id > 5) list.push(ws.id)
        return list.sort((a, b) => a - b)
    }

    function go(id) {
        // Lua and .conf Hyprland configs use different dispatch syntax
        Hyprland.dispatch(Hyprland.usingLua
            ? "hl.dsp.focus({ workspace = " + id + " })"
            : "workspace " + id)
    }

    BarButton {
        text: Theme.icon(0xf08c7)   // Arch logo
        textColor: Theme.accent
        onClicked: MenuState.toggle()
    }

    Repeater {
        model: parent.ids
        BarButton {
            required property int modelData
            readonly property bool focused: Hyprland.focusedWorkspace?.id === modelData
            readonly property bool exists: Hyprland.workspaces.values.some(w => w.id === modelData)

            implicitWidth: 20
            textSize: Theme.fontSize
            text: focused ? Theme.icon(0xf14fb) : modelData   // Omarchy active marker
            opacity: focused || exists ? 1 : 0.45
            onClicked: parent.go(modelData)
        }
    }
}
