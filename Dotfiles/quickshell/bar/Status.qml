import qs
import qs.clipboard
import qs.notifications
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire

Row {
    spacing: 2

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    function tui(app) {
        Quickshell.execDetached(["kitty", "--class", "tui-float", "-e", app])
    }

    BarButton {   // clipboard history
        text: Theme.icon(0xf014c)
        onClicked: ClipState.toggle()
    }
    BarButton {   // Bluetooth -> bluetui
        text: Theme.icon(Bluetooth.defaultAdapter?.enabled ? 0xf00af : 0xf00b2)
        onClicked: parent.tui("bluetui")
    }
    BarButton {   // Wi-Fi -> nmtui with NetworkManager, else impala (iwd)
        text: Theme.icon(0xf0928)
        onClicked: Quickshell.execDetached(["kitty", "--class", "tui-float", "-e", "sh", "-c",
            "if systemctl is-active -q NetworkManager; then exec nmtui; else exec impala; fi"])
    }
    BarButton {   // Volume -> wiremix, scroll to change
        readonly property var audio: parent.sink?.audio ?? null
        text: {
            if (!audio || audio.muted) return Theme.icon(0xf075f)
            if (audio.volume > 0.6) return Theme.icon(0xf028)
            return Theme.icon(audio.volume > 0.2 ? 0xf027 : 0xf026)
        }
        onClicked: parent.tui("wiremix")
        onScrolled: step => {
            if (audio) audio.volume = Math.max(0, Math.min(1, audio.volume + step * 0.05))
        }
    }
    BarButton {   // notification center
        text: Theme.icon(0xf009a)
        textColor: Notifs.history.length > 0 ? Theme.accent : Theme.foreground
        onClicked: Notifs.centerOpen = !Notifs.centerOpen
    }
}
