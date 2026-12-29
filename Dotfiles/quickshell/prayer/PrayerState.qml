pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "times.js" as Times

Singleton {
    id: root
    // settings: location, method (Karachi 18/18), asr 2 = Hanafi, 1 = others
    readonly property real latitude: 33.6844
    readonly property real longitude: 73.0479
    readonly property int asrFactor: 2
    readonly property string soundDir: Quickshell.env("HOME") + "/Music"

    property bool open: false
    property alias playing: player.running
    property var alarms: []   // { at: minutes, name, sound }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property int now: clock.date.getHours() * 60 + clock.date.getMinutes()
    property var custom: ({})   // prayer name -> minutes, set by hand
    readonly property var prayers: Times.calc(clock.date, latitude, longitude, 18, 18, asrFactor)
        .map(p => ({ name: p.name, at: custom[p.name] ?? p.at, edited: p.name in custom }))
    readonly property string next: prayers.reduce((best, p) =>
        (p.at - now + 1439) % 1440 < (best.at - now + 1439) % 1440 ? p : best).name

    function toggle() { open = !open }
    function stop() { player.running = false }

    function left(at) {
        const m = (at - now + 1440) % 1440
        return m === 0 ? "now" : "in " + (m >= 60 ? Math.floor(m / 60) + "h " : "") + (m % 60) + "m"
    }
    function format(at) {
        return Qt.formatTime(new Date(2000, 0, 1, Math.floor(at / 60), at % 60), "h:mm AP")
    }

    function ring(name, sound) {
        const file = sound.startsWith("/") ? sound : soundDir + "/" + sound
        player.running = false
        player.command = ["mpv", "--no-video", "--really-quiet", file]
        player.running = true
        Quickshell.execDetached(["notify-send", "-a", "Alarm", name, format(now)])
    }

    // accepts "17:30" or "5:30 pm"
    function parse(time) {
        const m = time.trim().match(/^(\d{1,2}):(\d{2})\s*([ap]m)?$/i)
        if (!m) return -1
        let h = Number(m[1])
        const min = Number(m[2])
        if (min > 59 || (m[3] ? h < 1 || h > 12 : h > 23)) return -1
        if (m[3]) h = h % 12 + (m[3].toLowerCase() === "pm" ? 12 : 0)
        return h * 60 + min
    }
    // empty text goes back to the calculated time
    function setPrayer(name, time) {
        const next = Object.assign({}, custom)
        const at = parse(time)
        if (time.trim() === "") delete next[name]
        else if (at >= 0) next[name] = at
        else return false
        custom = next
        timeStore.setText(JSON.stringify(custom))
        return true
    }
    function add(time, name, sound) {
        const at = parse(time)
        if (at < 0) return false
        save([...alarms, { at: at, name: name.trim() || "Alarm",
                           sound: sound.trim() || "adan.mp3" }])
        return true
    }
    function remove(i) { save(alarms.filter((a, n) => n !== i)) }
    function save(list) {
        alarms = list.sort((a, b) => a.at - b.at)
        store.setText(JSON.stringify(alarms))
    }

    onNowChanged: {
        for (const p of prayers) if (p.at === now) ring(p.name, "adan.mp3")
        for (const a of alarms) if (a.at === now) ring(a.name, a.sound)
    }

    Process { id: player }
    FileView {
        id: store
        path: Quickshell.statePath("alarms.json")
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: timeStore
        path: Quickshell.statePath("prayer-times.json")
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try { custom = JSON.parse(timeStore.text()) } catch (e) { custom = ({}) }
        try { alarms = JSON.parse(store.text()) } catch (e) { alarms = [] }
    }

    IpcHandler {
        target: "prayer"
        function toggle(): void { root.toggle() }
        function stop(): void { root.stop() }
        function test(): void { root.ring("Test", "adan.mp3") }
    }
}
