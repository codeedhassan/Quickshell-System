import qs
import QtQuick
import Quickshell

BarButton {
    property bool showDate: false

    SystemClock { id: clock; precision: SystemClock.Minutes }

    text: Qt.formatDateTime(clock.date, showDate ? "d MMMM yyyy" : "dddd h:mm AP")
    textSize: Theme.fontSize
    onClicked: showDate = !showDate
}
