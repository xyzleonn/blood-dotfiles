import Quickshell
import QtQuick
import qs

// 07 · CHRONO — editorial Blood desktop clock with seconds progress bar & week number.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 340
    implicitHeight: 196

    SystemClock { id: clock; precision: SystemClock.Seconds }

    function isoWeek(d) {
        const dt = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        dt.setUTCDate(dt.getUTCDate() + 4 - (dt.getUTCDay() || 7));
        const yearStart = new Date(Date.UTC(dt.getUTCFullYear(), 0, 1));
        return Math.ceil((((dt - yearStart) / 86400000) + 1) / 7);
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "07 · CHRONO"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "WK " + String(root.isoWeek(clock.date)).padStart(2, "0") + " // " + clock.date.getFullYear(); color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Big time display
    Row {
        y: 38; spacing: 6
        Text {
            text: Qt.formatTime(clock.date, Config.s.clock24 ? "HH" : "hh")
            color: Theme.text; font { family: "Anton"; pixelSize: 88 }
        }
        Text {
            text: ":"
            color: Theme.primary; font { family: "Anton"; pixelSize: 88 }
            opacity: clock.date.getSeconds() % 2 === 0 ? 1.0 : 0.35
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }
        Text {
            text: Qt.formatTime(clock.date, "mm")
            color: Theme.text; font { family: "Anton"; pixelSize: 88 }
        }
        Column {
            anchors.bottom: parent.bottom; anchors.bottomMargin: 18; leftPadding: 6; spacing: 2
            Text { text: Qt.formatTime(clock.date, "ss"); color: "#ff4057"; font { family: "OpenMono Condensed Medium"; pixelSize: 24; bold: true } }
            Text { visible: !Config.s.clock24; text: Qt.formatTime(clock.date, "AP"); color: Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
        }
    }

    // Seconds sweep progress bar
    Rectangle {
        y: 148; width: parent.width; height: 4; color: "#1d1d1d"
        Rectangle {
            height: 4; color: Theme.primary
            width: parent.width * ((clock.date.getSeconds() + 1) / 60.0)
            Behavior on width { NumberAnimation { duration: 220 } }
        }
    }

    // Date row
    Row {
        y: 164; spacing: 10
        BloodDrop { size: 15; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
        Text {
            text: Qt.locale("en_GB").toString(clock.date, "dddd, d MMMM").toUpperCase()
            color: Theme.muted; font { family: Theme.mono; pixelSize: 13; bold: true; letterSpacing: 1.4 }
        }
    }
    TapHandler { onTapped: UI.toggle("calendar") }
}
