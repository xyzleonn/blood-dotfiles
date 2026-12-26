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

    property real scroll: 0
    property real peak: 0
    property real avg: 0
    property int samples: 0

    Timer {
        interval: 33; repeat: true; running: root.awake
        onTriggered: {
            const speed = 0.012 + Stats.cpu * 0.022;
            root.scroll = (root.scroll + speed) % 1.0;
            if (Stats.cpu > root.peak) root.peak = Stats.cpu;
            root.samples++;
            root.avg += (Stats.cpu - root.avg) / Math.min(root.samples, 60);
            scope.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "04 · ECG SCOPE"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "LIVE // " + Math.round(Stats.cpu * 100) + "%"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Oscilloscope Canvas
    Canvas {
        id: scope
        y: 40; width: root.width; height: 148
        onPaint: {
            const c = getContext("2d");
            const w = width, h = height;
            c.reset();
            c.fillStyle = "#0a0a0a";
            c.fillRect(0, 0, w, h);
            c.strokeStyle = "#262626";
            c.lineWidth = 2;
            c.strokeRect(1, 1, w - 2, h - 2);

            // Fine grid
            c.strokeStyle = "#191817";
            c.lineWidth = 1;
            for (let gx = 24; gx < w; gx += 24) { c.beginPath(); c.moveTo(gx, 1); c.lineTo(gx, h - 1); c.stroke(); }
            for (let gy = 24; gy < h; gy += 24) { c.beginPath(); c.moveTo(1, gy); c.lineTo(w - 1, gy); c.stroke(); }

            // P-QRS-T waveform scaled by live CPU load
            const mid = h * 0.58;
            const amp = 0.65 + Stats.cpu * 0.65;
            c.strokeStyle = "#dc1f3a";
            c.lineWidth = 2.6;
            c.beginPath();
            let lastY = mid;
            const endX = w - 20;
            for (let i = 0; i <= endX; i++) {
                const u = ((i / 120.0) - root.scroll + 10.0) % 1.0;
                let dy = 0;
                if (u > 0.14 && u < 0.22) dy = -8 * Math.sin((u - 0.14) / 0.08 * Math.PI);
                else if (u > 0.30 && u < 0.34) dy = 12;
                else if (u >= 0.34 && u < 0.40) dy = -48 * Math.sin((u - 0.34) / 0.06 * Math.PI);
                else if (u >= 0.40 && u < 0.45) dy = 19;
                else if (u > 0.58 && u < 0.72) dy = -12 * Math.sin((u - 0.58) / 0.14 * Math.PI);
                const py = mid + dy * amp;
                if (i === 0) c.moveTo(i + 4, py);
                else c.lineTo(i + 4, py);
                lastY = py;
            }
            c.stroke();

            // Bright leading square stylus dot
            c.fillStyle = "#edece7";
            c.fillRect(endX, lastY - 4, 8, 8);
        }
    }

    // Bottom readout
    Row {
        y: 204; spacing: 14
        Rectangle {
            width: 9; height: 9; anchors.verticalCenter: parent.verticalCenter; color: "#ff4057"
            SequentialAnimation on opacity { running: root.awake; loops: Animation.Infinite; PropertyAnimation { to: 0.3; duration: 600 } PropertyAnimation { to: 1.0; duration: 600 } }
        }
        Text { text: "LIVE"; color: "#ff4057"; font { family: Theme.mono; pixelSize: 12; bold: true } }
        Text { text: "PEAK " + Math.round(root.peak * 100) + "%   AVG " + Math.round(root.avg * 100) + "%"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12 } }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
