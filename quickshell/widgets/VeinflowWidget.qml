import QtQuick
import qs

// 01 · VEINFLOW — arterial blood stream with Bayer-dithered biconcave erythrocytes.
// Flow speed scales live with Stats.cpu.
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

    property real phase: 0
    readonly property int cpuPct: Math.round(Stats.cpu * 100)
    readonly property real flowMult: 0.7 + Stats.cpu * 2.1

    Timer {
        interval: 33; repeat: true; running: root.awake
        onTriggered: {
            root.phase = (root.phase + 0.008 * root.flowMult) % 1.0;
            vessel.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "01 · VEINFLOW"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "CPU LOAD"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Vessel Canvas
    Canvas {
        id: vessel
        y: 38; width: root.width; height: 98
        readonly property var cells: [
            { x: 0.08, y: 0.50, rm: 16, rn: 11, a: -18 },
            { x: 0.24, y: 0.36, rm: 13, rn: 9,  a: 22  },
            { x: 0.40, y: 0.62, rm: 17, rn: 12, a: -8  },
            { x: 0.58, y: 0.42, rm: 15, rn: 10, a: 16  },
            { x: 0.74, y: 0.58, rm: 16, rn: 11, a: -24 },
            { x: 0.90, y: 0.38, rm: 13, rn: 9,  a: 12  }
        ]
        onPaint: {
            const c = getContext("2d");
            const w = width, h = height;
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            c.fillStyle = "#0a0a0a";
            c.fillRect(0, 0, w, h);
            c.strokeStyle = "#2e2c2a";
            c.lineWidth = 2;
            c.strokeRect(1, 1, w - 2, h - 2);

            // Vessel wall hatching
            c.fillStyle = "#2e080e";
            for (let gx = 4; gx < w - 4; gx += 8) {
                c.fillRect(gx, 2, 4, 5);
                c.fillRect(gx, h - 7, 4, 5);
            }
            c.fillStyle = "#5c0c18";
            c.fillRect(2, 9, w - 4, 2);
            c.fillRect(2, h - 11, w - 4, 2);

            // Subtle Bayer plasma stream
            const cell = 6;
            const shift = root.phase * 40;
            for (let gy = 14; gy < h - 14; gy += cell) {
                const axis = 1.0 - Math.abs((gy - h / 2) / (h / 2 - 12));
                for (let gx = 4; gx < w - 4; gx += cell) {
                    const wave = Math.sin((gx - shift * 3) * 0.08 + gy * 0.05) * 0.16;
                    const lum = axis * 0.62 + wave;
                    const b = bayer[(gy / cell | 0) % 4][(gx / cell | 0) % 4];
                    if (lum > 0.56 + (b - 0.5) * 0.3) c.fillStyle = "#5c0c18";
                    else if (lum > 0.28 + (b - 0.5) * 0.3) c.fillStyle = "#2e080e";
                    else continue;
                    c.fillRect(gx, gy, cell - 2, cell - 2);
                }
            }

            // Biconcave 3D red blood cells (no tails!)
            for (let i = 0; i < cells.length; i++) {
                const d = cells[i];
                const fx = (d.x + root.phase) % 1.0;
                const cx = fx * (w + 48) - 24;
                const cy = d.y * h + Math.sin(root.phase * Math.PI * 2 + i * 1.7) * 4;
                const ang = (d.a + Math.sin(root.phase * Math.PI * 2 + i) * 8) * Math.PI / 180;
                c.save();
                c.translate(cx, cy);
                c.rotate(ang);
                // Outer rim
                c.fillStyle = "#dc1f3a";
                c.beginPath(); c.ellipse(-d.rm, -d.rn, d.rm * 2, d.rn * 2); c.fill();
                c.strokeStyle = "#ff4057"; c.lineWidth = 1.5; c.stroke();
                // Upper-left specular arc
                c.fillStyle = "#ff4057";
                c.beginPath(); c.ellipse(-d.rm * 0.72, -d.rn * 0.72, d.rm * 1.2, d.rn * 0.9); c.fill();
                // Inner biconcave dimple
                c.fillStyle = "#2e080e";
                c.beginPath(); c.ellipse(-d.rm * 0.45, -d.rn * 0.42, d.rm * 0.9, d.rn * 0.84); c.fill();
                c.restore();
            }
        }
    }

    // Readout
    Row {
        y: 148; spacing: 18
        Text { text: Stats.cpuReady ? root.cpuPct + "%" : "—"; color: Theme.text; font { family: "Anton"; pixelSize: 46 } }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: 2
            Text { visible: Stats.cpuReady; text: "FLOW SPEED  " + root.flowMult.toFixed(1) + "×"; color: "#ff4057"; font { family: Theme.mono; pixelSize: 13; bold: true } }
            Text { text: Stats.cpuReady ? "0.7–2.8× AT 0–100% CPU" : "SAMPLING CPU"; color: Theme.muted; font { family: Theme.mono; pixelSize: 11 } }
        }
    }

    // Segmented CPU ticks
    Row {
        y: 214; width: parent.width; spacing: 4
        Repeater {
            model: 28
            Rectangle {
                required property int index
                width: (root.width - 27 * 4) / 28; height: 10
                color: index < Math.round(Stats.cpu * 28) ? (index > 22 ? "#ff4057" : Theme.primary) : "#1d1d1d"
            }
        }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
