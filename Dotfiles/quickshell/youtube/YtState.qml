pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    property alias busy: proc.running
    property real progress: 0
    property string status: ""
    property string error: ""
    property bool cancelled: false

    function toggle() { open = !open }
    function cancel() { cancelled = true; proc.running = false }

    // height 0 means audio only
    function download(url, height) {
        url = url.trim()
        if (busy) return
        if (!/^https?:\/\//.test(url)) { status = "Paste a valid link"; return }
        const home = Quickshell.env("HOME")
        const args = ["yt-dlp", "--no-playlist", "--newline", "-o", "%(title)s [%(id)s].%(ext)s"]
        if (height === 0)
            args.push("-P", home + "/Music", "-x", "--audio-format", "mp3", "--audio-quality", "0")
        else   // h264 first: old Intel graphics cannot decode VP9/AV1
            args.push("-P", home + "/Videos",
                      "-f", "bv*[height<=" + height + "]+ba/b[height<=" + height + "]",
                      "-S", "vcodec:h264,acodec:m4a", "--merge-output-format", "mp4")
        args.push("--", url)
        progress = 0; error = ""; cancelled = false; status = "Starting…"
        proc.command = args
        proc.running = true
    }

    Process {
        id: proc
        stdout: SplitParser {
            onRead: line => {
                const m = line.match(/\[download\]\s+([\d.]+)%/)
                if (m) { root.progress = m[1] / 100; root.status = "Downloading " + m[1] + "%" }
                else if (/^\[(Merger|ExtractAudio)\]/.test(line)) root.status = "Converting…"
            }
        }
        stderr: SplitParser {
            onRead: line => { if (line.startsWith("ERROR")) root.error = line }
        }
        onExited: code => {
            root.status = root.cancelled ? "Cancelled"
                : code === 0 ? "Saved" : (root.error || "Download failed")
            if (!root.cancelled)
                Quickshell.execDetached(["notify-send", "-a", "YouTube", root.status])
        }
    }

    IpcHandler {
        target: "youtube"
        function toggle(): void { root.toggle() }
    }
}
