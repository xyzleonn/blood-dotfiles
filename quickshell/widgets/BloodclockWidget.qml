import Quickshell
import QtQuick
import qs

// 07 · CHRONO V2 — split-flap Anton digit cards + Bayer-dithered Blood-drop pendulum.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 372
    implicitHeight: 220

    SystemClock { id: clock; precision: SystemClock.Seconds }

    function isoWeek(d) {
        const dt = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        dt.setUTCDate(dt.getUTCDate() + 4 - (dt.getUTCDay() || 7));
        const yearStart = new Date(Date.UTC(dt.getUTCFullYear(), 0, 1));
        return Math.ceil((((dt - yearStart) / 86400000) + 1) / 7);
    }

    property real swing: 0
    Timer {
        interval: 33; repeat: true; running: root.awake
        onTriggered: {
            root.swing = Math.sin(Date.now() / 1000.0 * Math.PI) * 22;
            pendulum.requestPaint();
        }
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

    // Split-flap cards
    component Flap: Rectangle {
        property string value
        property bool accent: false
        width: 108; height: 112
        color: "#0a0a0a"; border { width: 2; color: Theme.outline }
        Text { anchors.centerIn: parent; text: parent.value; color: Theme.text; font { family: "Anton"; pixelSize: 70 } }
        Rectangle { anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter } height: 4; color: "#141212" }
        Rectangle { width: 7; height: 12; anchors { left: parent.left; leftMargin: -2; verticalCenter: parent.verticalCenter } color: parent.accent ? Theme.primary : Theme.muted }
        Rectangle { width: 7; height: 12; anchors { right: parent.right; rightMargin: -2; verticalCenter: parent.verticalCenter } color: parent.accent ? Theme.primary : Theme.muted }
    }

    Row {
        y: 42; spacing: 10
        Flap { value: Config.s.clock24 ? Qt.formatTime(clock.date, "HH") : String((clock.date.getHours() % 12) || 12).padStart(2, "0"); accent: true }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: 16
            Rectangle { width: 8; height: 8; color: "#ff4057"; opacity: clock.date.getSeconds() % 2 === 0 ? 1 : 0.3 }
            Rectangle { width: 8; height: 8; color: "#ff4057"; opacity: clock.date.getSeconds() % 2 === 0 ? 1 : 0.3 }
        }
        Flap { value: Qt.formatTime(clock.date, "mm") }
    }

    // Blood-drop pendulum (right)
    Canvas {
        id: pendulum
        x: 256; y: 36; width: 116; height: 126
        onPaint: {
            const c = getContext("2d");
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            const px = 58, py = 8;
            const bx = px + root.swing, by = 82;
            c.fillStyle = "#edece7";
            c.fillRect(px - 12, py - 3, 24, 5);
            c.strokeStyle = "#a2a2a2"; c.lineWidth = 2;
            c.beginPath(); c.moveTo(px, py); c.lineTo(bx, by - 12); c.stroke();
            for (let gy = -16; gy <= 16; gy += 3) {
                for (let gx = -12; gx <= 12; gx += 3) {
                    const u = gx / 12.0, v = (gy - 3) / 14.0;
                    const inside = (gy >= 0 && u * u + v * v <= 0.92) || (gy < 0 && Math.abs(gx) <= (gy + 16) * 0.72);
                    if (!inside) continue;
                    const ba = bayer[(Math.abs(Math.round(by + gy)) / 3 | 0) % 4][(Math.abs(Math.round(bx + gx)) / 3 | 0) % 4];
                    c.fillStyle = (gx < -2 && gy < 2 && ba < 0.7) ? "#edece7" : (gx < 2 ? "#ff4057" : (ba < 0.8 ? "#dc1f3a" : "#5c0c18"));
                    c.fillRect(bx + gx, by + gy, 2.6, 2.6);
                }
            }
            c.fillStyle = "#ff4057";
            c.font = "bold 11px monospace";
            c.textAlign = "center";
            c.fillText("SEC : " + Qt.formatTime(clock.date, "ss"), px, 118);
        }
    }

    // Seconds bar
    Rectangle {
        y: 170; width: parent.width; height: 5; color: "#1d1d1d"
        Rectangle {
            height: 5; color: Theme.primary
            width: parent.width * ((clock.date.getSeconds() + 1) / 60.0)
            Behavior on width { NumberAnimation { duration: 220 } }
        }
    }

    // Date line
    Row {
        y: 188; width: parent.width
        Text {
            width: parent.width - 70
            text: "▸ " + Qt.locale("en_GB").toString(clock.date, "dddd, d MMMM yyyy").toUpperCase()
            color: "#edece7"; font { family: Theme.mono; pixelSize: 12; bold: true; letterSpacing: 1.0 }
        }
        Text { width: 70; horizontalAlignment: Text.AlignRight; text: Qt.formatDateTime(clock.date, "t"); color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 11; bold: true } }
    }
    TapHandler { onTapped: UI.toggle("calendar") }
}
