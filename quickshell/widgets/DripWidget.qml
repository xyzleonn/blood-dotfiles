import QtQuick
import qs

// 06 · DRIP PUMP — detailed drip chamber with steel needle, roller clamp, falling Blood drop & splash.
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

    readonly property int dpm: Stats.cpuReady ? Math.round(28 + Stats.cpu * 112) : 0
    property real dropPhase: 0

    Timer {
        interval: 33; repeat: true; running: root.awake && root.dpm > 0
        property double lastTick: 0
        onRunningChanged: if (running) lastTick = Date.now()
        onTriggered: {
            const now = Date.now();
            const elapsed = Math.max(0, now - lastTick);
            lastTick = now;
            root.dropPhase = (root.dropPhase + root.dpm * elapsed / 60000) % 1;
            drop.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "06 · DRIP PUMP"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "SIMULATED DRIP RATE"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Drip Chamber Canvas
    Canvas {
        id: chamber
        x: 6; y: 40; width: 138; height: 184
        onPaint: {
            const c = getContext("2d");
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            const cx = 14, cy = 18, cw = 88, ch = 154;

            // Incoming tube + rubber stopper
            c.fillStyle = "#dc1f3a";
            c.fillRect(cx + cw / 2 - 2, 0, 4, cy - 2);
            c.fillStyle = "#302c2a"; c.strokeStyle = "#edece7"; c.lineWidth = 2;
            c.fillRect(cx + 10, cy - 6, cw - 20, 14);
            c.strokeRect(cx + 10, cy - 6, cw - 20, 14);

            // Glass chamber body
            c.fillStyle = "#0a0a0a"; c.strokeStyle = "#edece7"; c.lineWidth = 2;
            c.beginPath();
            c.moveTo(cx, cy + 8); c.lineTo(cx + cw, cy + 8);
            c.lineTo(cx + cw, cy + ch - 24); c.lineTo(cx + cw - 14, cy + ch);
            c.lineTo(cx + 14, cy + ch); c.lineTo(cx, cy + ch - 24);
            c.closePath(); c.fill(); c.stroke();

            // Subtle glass reflection
            c.fillStyle = "#363432";
            c.fillRect(cx + 7, cy + 16, 2, ch - 46);

            // Steel drip nozzle
            c.fillStyle = "#edece7";
            c.beginPath();
            c.moveTo(cx + cw / 2 - 7, cy + 10); c.lineTo(cx + cw / 2 + 7, cy + 10);
            c.lineTo(cx + cw / 2 + 3, cy + 28); c.lineTo(cx + cw / 2 - 3, cy + 28);
            c.closePath(); c.fill();

            const poolY = cy + ch - 48;
            // Bayer-dithered bottom pool
            for (let gy = poolY; gy < cy + ch - 2; gy += 3) {
                const t = (gy - poolY) / 48.0;
                const inset = Math.max(0, Math.floor((gy - (cy + ch - 24)) * 0.6));
                for (let gx = cx + 4 + inset; gx < cx + cw - 4 - inset; gx += 3) {
                    const ba = bayer[(gy / 3 | 0) % 4][(gx / 3 | 0) % 4];
                    c.fillStyle = gy < poolY + 4 ? "#ff4057" : (t < 0.55 + (ba - 0.5) * 0.3 ? "#dc1f3a" : "#5c0c18");
                    c.fillRect(gx, gy, 2, 2);
                }
            }

            // Side tube + roller clamp
            const tx = cx + cw + 14;
            c.fillStyle = "#262626";
            c.fillRect(tx - 2, cy + 12, 4, ch - 12);
            c.fillStyle = "#2a2826"; c.strokeStyle = "#a2a2a2"; c.lineWidth = 1;
            c.fillRect(tx - 6, cy + 60, 12, 44);
            c.strokeRect(tx - 6, cy + 60, 12, 44);
            c.fillStyle = "#dc1f3a"; c.strokeStyle = "#edece7";
            c.beginPath(); c.arc(tx, cy + 82, 7, 0, Math.PI * 2); c.fill(); c.stroke();
        }
    }

    Canvas {
        id: drop
        anchors.fill: chamber
        visible: root.dpm > 0
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const cx = 14, cy = 18, cw = 88, ch = 154;
            // Falling Blood drop
            const dx = cx + cw / 2;
            const poolY = cy + ch - 48;
            if (root.dropPhase < 0.78) {
                c.save();
                c.beginPath();
                c.rect(0, 0, width, poolY);
                c.clip();
                const t = root.dropPhase / 0.78;
                const dy = cy + 44 + (t * t) * (poolY - (cy + 44)); // drop tip starts at the nozzle end, cy + 28
                // Motion trail tick
                c.fillStyle = "#5c0c18";
                c.fillRect(dx - 1, Math.max(cy + 30, dy - 28), 2, 16);
                // Drop shape
                c.fillStyle = "#dc1f3a";
                c.beginPath();
                c.moveTo(dx, dy - 16); c.lineTo(dx + 10, dy + 1); c.lineTo(dx - 10, dy + 1);
                c.closePath(); c.fill();
                c.beginPath(); c.arc(dx, dy + 2, 10, 0, Math.PI * 2); c.fill();
                // Highlight pip
                c.fillStyle = "#edece7";
                c.fillRect(dx - 5, dy - 2, 3, 6);
                c.restore();
            }

            // Splash crown on impact
            if (root.dropPhase >= 0.78) {
                const st = (root.dropPhase - 0.78) / 0.22;
                const spread = 8 + st * 22;
                const lift = Math.sin(st * Math.PI) * 14;
                c.fillStyle = "#ff4057";
                c.fillRect(dx - spread, poolY - lift, 4, 4);
                c.fillRect(dx + spread - 4, poolY - lift, 4, 4);
                c.fillStyle = "#edece7";
                c.fillRect(dx - 20 * (1 - st * 0.4), poolY - 1, 40 * (1 - st * 0.4), 2);
            }

        }
    }

    // Metrics
    Column {
        x: 158; y: 46; width: root.width - 158; spacing: 6
        Row {
            spacing: 8
            Text { text: root.dpm > 0 ? root.dpm : "—"; color: Theme.text; font { family: "Anton"; pixelSize: 48 } }
            Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 10; text: "DROPS/MIN"; color: Theme.primary; font { family: "OpenMono Condensed Medium"; pixelSize: 18; bold: true } }
        }
        Text { text: "28–140 DPM AT 0–100% CPU"; color: Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
        Rectangle { width: parent.width; height: 1; color: Theme.outline }
        Text { text: "CPU LOAD  " + (Stats.cpuReady ? Math.round(Stats.cpu * 100) + "%" : "SAMPLING"); color: "#edece7"; font { family: Theme.mono; pixelSize: 13; bold: true } }
        Text { visible: Stats.gpu >= 0; text: "▸ GPU   " + Math.round(Stats.gpu * 100) + "%"; color: "#edece7"; font { family: Theme.mono; pixelSize: 13; bold: true } }
        Text { visible: Stats.memTotal > 0; text: "▸ RAM   " + Math.round(Stats.mem * 100) + "%"; color: "#edece7"; font { family: Theme.mono; pixelSize: 13; bold: true } }
        Text { visible: Stats.uptime !== ""; text: "UPTIME  " + Stats.uptime; color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 11; bold: true } }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
