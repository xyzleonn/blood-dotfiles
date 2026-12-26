import QtQuick
import qs

// 04 · ECG SCOPE — live scrolling P-QRS-T oscilloscope driven by Stats.cpu.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 372
    implicitHeight: 234

    property bool counted: false
    function count(on) { if (on !== counted) { counted = on; Stats.viewers += on ? 1 : -1; } }
    onAwakeChanged: count(awake)
    Component.onDestruction: count(false)

    readonly property var history: Stats.cpuPast
    readonly property real peak: history.length ? Math.max(...history) : 0
    readonly property real average: history.length ? history.reduce((sum, load) => sum + load, 0) / history.length : 0

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "04 · ECG SCOPE"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "CPU LOAD  " + (Stats.cpuReady ? Math.round(Stats.cpu * 100) + "%" : "SAMPLING"); color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    Rectangle {
        y: 40; width: root.width; height: 148
        color: "#0a0a0a"; border.color: "#262626"
        Graph {
            anchors.fill: parent
            anchors.margins: 6
            past: root.history
        }
    }

    Row {
        y: 204; spacing: 14
        Text { text: "LAST ~2 MIN"; color: "#ff4057"; font { family: Theme.mono; pixelSize: 12; bold: true } }
        Text {
            text: root.history.length ? "PEAK " + Math.round(root.peak * 100) + "%   AVG " + Math.round(root.average * 100) + "%" : "WAITING FOR SAMPLES"
            color: Theme.muted; font { family: Theme.mono; pixelSize: 12 }
        }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
