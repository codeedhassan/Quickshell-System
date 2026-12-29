pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The notification daemon plus its history
Singleton {
    id: root
    property var history: []      // newest first, shown in the center
    property var popups: []       // currently on screen
    property bool centerOpen: false

    Component {
        id: entry
        QtObject {
            property var ref
            property string app
            property string summary
            property string body
            property string image
            property string appIcon
            property bool critical
            property string time
        }
    }

    function hidePopup(e) { popups = popups.filter(x => x !== e) }

    function remove(e) {
        hidePopup(e)
        history = history.filter(x => x !== e)
        if (e.ref) e.ref.dismiss()
        e.destroy()
    }

    function clear() { history.slice().forEach(remove) }

    function open(e) {
        const action = e.ref?.actions.find(a => a.identifier === "default")
        if (action) action.invoke()
        remove(e)
    }

    NotificationServer {
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: false

        onNotification: n => {
            n.tracked = true
            const e = entry.createObject(root, {
                ref: n,
                app: n.appName,
                summary: n.summary,
                body: n.body,
                image: n.image,
                appIcon: n.appIcon,
                critical: n.urgency === NotificationUrgency.Critical,
                time: Qt.formatTime(new Date(), "HH:mm")
            })
            // apps may update or close a notification later
            n.summaryChanged.connect(() => { if (e) e.summary = n.summary })
            n.bodyChanged.connect(() => { if (e) e.body = n.body })
            n.closed.connect(() => { if (e) { e.ref = null; e.image = "" } })

            root.history = [e, ...root.history]
            root.popups = [e, ...root.popups].slice(0, 4)
            if (root.history.length > 50) root.remove(root.history[50])
        }
    }
}
