import Quickshell
import QtQuick
import qs

// 08 · CALENDAR V2 — punch-card print calendar with Bayer blood-moon & stamped today.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 340
    implicitHeight: 92 + Math.ceil(root.cells.length / 7) * 30 + 4

    SystemClock { id: clock; precision: SystemClock.Hours }

    readonly property int year: clock.date.getFullYear()
    readonly property int month: clock.date.getMonth()
    readonly property int today: clock.date.getDate()
    readonly property int firstOffset: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property var cells: {
        const list = [];
        for (let i = 0; i < firstOffset; i++) list.push(0);
        for (let d = 1; d <= daysInMonth; d++) list.push(d);
        while (list.length % 7 !== 0) list.push(0);
        return list;
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "08 · CALENDAR"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale("en_GB").toString(clock.date, "MMM yyyy").toUpperCase(); color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Punch-card perforations + clear Bayer blood-moon icon (no overlap with SU!)
    Row {
        x: 4; y: 36; spacing: 11
        Repeater {
            model: 14
            Rectangle { width: 8; height: 8; color: "#0a0a0a"; border { width: 1; color: "#2e2c2a" } }
        }
    }
    Canvas {
        x: root.width - 34; y: 30; width: 28; height: 28
        onPaint: {
            const c = getContext("2d");
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            const mx = 14, my = 14, mr = 12;
            for (let gy = -mr; gy <= mr; gy += 2) {
                for (let gx = -mr; gx <= mr; gx += 2) {
                    if (gx * gx + gy * gy > mr * mr) continue;
                    const lum = 0.55 - (gx / mr) * 0.6;
                    const ba = bayer[(Math.abs(my + gy) / 2 | 0) % 4][(Math.abs(mx + gx) / 2 | 0) % 4];
                    c.fillStyle = lum > 0.72 + (ba - 0.5) * 0.3 ? "#ff4057" : (lum > 0.35 + (ba - 0.5) * 0.3 ? "#dc1f3a" : "#2e080e");
                    c.fillRect(mx + gx, my + gy, 2, 2);
                }
            }
        }
    }

    // Weekdays
    Row {
        y: 62; width: parent.width
        Repeater {
            model: ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
            Text {
                required property string modelData
                required property int index
                width: root.width / 7; height: 20
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                text: modelData; color: index >= 5 ? Theme.primary : Theme.muted
                font { family: Theme.mono; pixelSize: 11; bold: true; letterSpacing: 1.0 }
            }
        }
    }
    Rectangle { y: 84; width: parent.width; height: 1; color: Theme.outline }

    // Days grid
    Grid {
        y: 92; width: parent.width; columns: 7
        Repeater {
            model: root.cells
            Item {
                required property int modelData
                required property int index
                readonly property bool isToday: modelData === root.today
                readonly property bool weekend: (index % 7) >= 5
                width: root.width / 7; height: 30
                Rectangle {
                    anchors { fill: parent; margins: 2 }
                    color: parent.isToday ? Theme.primary : (parent.modelData > 0 && parent.weekend ? "#160c0e" : "transparent")
                    border { width: parent.modelData > 0 && !parent.isToday && parent.weekend ? 1 : 0; color: "#40141a" }
                    rotation: parent.isToday ? -1.4 : 0
                    Text {
                        anchors.centerIn: parent
                        visible: parent.parent.modelData > 0
                        text: String(parent.parent.modelData).padStart(2, "0")
                        color: parent.parent.isToday ? Theme.ink : (parent.parent.weekend ? "#edece7" : Theme.muted)
                        font { family: Theme.mono; pixelSize: 12; bold: parent.parent.isToday }
                    }
                }
            }
        }
    }
    TapHandler { onTapped: UI.toggle("calendar") }
}
