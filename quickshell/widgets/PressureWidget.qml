import QtQuick
import qs

// 05 · PRESSURE — vertical Bayer-dithered blood-column sphygmomanometer for system power (W).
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

    property real peakW: 0
    property real minW: 999
    readonly property real watts: Stats.watts > 0 ? Stats.watts : Stats.cpu * 165
    readonly property real pct: Math.max(0.04, Math.min(1.0, watts / 300.0))

    onWattsChanged: {
        if (watts > peakW) peakW = watts;
        if (watts > 0 && watts < minW) minW = watts;
        tube.requestPaint();
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "05 · PRESSURE"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "SYS // POWER"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Vertical manometer tube
    Canvas {
        id: tube
        x: 6; y: 40; width: 108; height: 184
        onPaint: {
            const c = getContext("2d");
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            const cx = 12, cy = 8, cw = 44, ch = 166;

            // Glass tube
            c.fillStyle = "#0a0a0a"; c.strokeStyle = "#edece7"; c.lineWidth = 2;
            c.fillRect(cx, cy, cw, ch); c.strokeRect(cx, cy, cw, ch);
            // Metal cap + reservoir bulb
            c.fillStyle = "#a2a2a2";
            c.fillRect(cx - 5, cy - 4, cw + 10, 7);
            c.fillStyle = "#5c0c18"; c.strokeStyle = "#edece7"; c.lineWidth = 2;
            c.fillRect(cx - 7, cy + ch - 20, cw + 14, 24);
            c.strokeRect(cx - 7, cy + ch - 20, cw + 14, 24);

            // Bayer-dithered rising blood column
            const colH = Math.round((ch - 28) * root.pct);
            const topY = cy + ch - 20 - colH;
            const cell = 3;
            for (let gy = topY; gy < cy + ch - 20; gy += cell) {
                for (let gx = cx + 4; gx < cx + cw - 4; gx += cell) {
                    const ba = bayer[(gy / cell | 0) % 4][(gx / cell | 0) % 4];
                    if (gy - topY < 4) c.fillStyle = "#edece7";
                    else if ((gx - cx) < 15 && ba < 0.7) c.fillStyle = "#ff4057";
                    else if (ba < 0.78) c.fillStyle = "#dc1f3a";
                    else c.fillStyle = "#a4162a";
                    c.fillRect(gx, gy, cell, cell);
                }
            }

            // Graduated scale ticks
            c.font = "bold 10px monospace";
            for (let i = 0; i <= 12; i++) {
                const ty = cy + 12 + i * (ch - 38) / 12;
                const major = (i % 3 === 0);
                c.strokeStyle = i < 3 ? "#dc1f3a" : (major ? "#edece7" : "#686868");
                c.lineWidth = major ? 2 : 1;
                c.beginPath(); c.moveTo(cx + cw + 4, ty); c.lineTo(cx + cw + (major ? 16 : 9), ty); c.stroke();
                if (major) {
                    const val = 300 - (i / 3) * 75;
                    c.fillStyle = val >= 225 ? "#ff4057" : "#a2a2a2";
                    c.fillText(String(val), cx + cw + 20, ty + 4);
                }
            }
        }
    }

    // Readout
    Column {
        x: 132; y: 44; width: root.width - 132; spacing: 8
        Row {
            spacing: 8
            Text { text: Math.round(root.watts); color: Theme.text; font { family: "Anton"; pixelSize: 50 } }
            Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 10; text: "W"; color: Theme.primary; font { family: "OpenMono Condensed Medium"; pixelSize: 20; bold: true } }
        }
        Text {
            text: "PEAK " + Math.round(root.peakW) + "W  //  IDLE " + (root.minW < 900 ? Math.round(root.minW) : 0) + "W"
            color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 11; bold: true }
        }
        Rectangle { width: parent.width; height: 1; color: Theme.outline }
        Text { text: "LOAD INDEX"; color: Theme.muted; font { family: Theme.mono; pixelSize: 10; bold: true; letterSpacing: 1.0 } }
        Row {
            spacing: 4
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    width: 10; height: 14
                    color: index < Math.round(root.pct * 16) ? (index >= 12 ? "#ff4057" : Theme.primary) : "#1d1d1d"
                }
            }
        }
        Text { text: "▸ STATUS  " + (root.watts > 225 ? "ELEVATED" : "NOMINAL"); color: root.watts > 225 ? "#ff4057" : "#edece7"; font { family: Theme.mono; pixelSize: 12; bold: true } }
        Text { visible: Stats.uptime !== ""; text: "▸ UPTIME  " + Stats.uptime; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
