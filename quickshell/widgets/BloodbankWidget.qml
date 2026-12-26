import QtQuick
import qs

// 03 · BLOOD BANK — medical transfusion bags for live RAM and VRAM levels.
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

    property real wave: 0
    Timer {
        interval: 60; repeat: true; running: root.awake
        onTriggered: {
            root.wave = (root.wave + 0.18) % (Math.PI * 2);
            ramBag.requestPaint();
            if (vramBag.available) vramBag.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "03 · BLOOD BANK"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "RAM + VRAM"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    component Bag: Item {
        id: b
        property string title
        property string btype
        property bool available
        property real pct
        property string info
        property real seed: 0
        width: 160; height: 184
        onAvailableChanged: requestPaint()
        onPctChanged: requestPaint()
        function requestPaint() { cv.requestPaint(); }
        Canvas {
            id: cv
            width: 160; height: 160
            onPaint: {
                const c = getContext("2d");
                const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
                c.reset();
                const bx = 8, by = 14, bw = 144, bh = 126, ch = 10;

                // Top hanging collar + eyelet
                c.fillStyle = "#262422";
                c.beginPath();
                c.moveTo(bx + 18, by); c.lineTo(bx + bw - 18, by); c.lineTo(bx + bw - 26, by - 12); c.lineTo(bx + 26, by - 12);
                c.closePath(); c.fill();
                c.fillStyle = "#0a0a0a"; c.strokeStyle = "#a2a2a2"; c.lineWidth = 1;
                c.beginPath(); c.arc(bx + bw / 2, by - 6, 4, 0, Math.PI * 2); c.fill(); c.stroke();

                // Chamfered bag pouch
                c.fillStyle = "#0a0a0a"; c.strokeStyle = "#edece7"; c.lineWidth = 2;
                c.beginPath();
                c.moveTo(bx + ch, by); c.lineTo(bx + bw - ch, by);
                c.lineTo(bx + bw, by + ch); c.lineTo(bx + bw, by + bh - ch);
                c.lineTo(bx + bw - ch, by + bh); c.lineTo(bx + ch, by + bh);
                c.lineTo(bx, by + bh - ch); c.lineTo(bx, by + ch);
                c.closePath(); c.fill(); c.stroke();

                // Bayer-dithered blood fill with animated wavy meniscus
                const pct = b.available ? Math.max(0, Math.min(1, b.pct)) : 0;
                const innerH = bh - 14;
                const fillTop = by + bh - 7 - innerH * pct;
                const cell = 3;
                const fillHeight = Math.max(1, innerH * pct);
                for (let gx = bx + 7; pct > 0 && gx < bx + bw - 7; gx += cell) {
                    const surface = fillTop + Math.sin((gx - bx) * 0.14 + root.wave + b.seed) * 2.5;
                    const first = by + 7 + Math.max(0, Math.ceil((surface - by - 7) / cell)) * cell;
                    for (let gy = first; gy < by + bh - 7; gy += cell) {
                        const depth = (gy - surface) / fillHeight;
                        const ba = bayer[(gy / cell | 0) % 4][(gx / cell | 0) % 4];
                        if (gy - surface < 4) c.fillStyle = "#ff4057";
                        else if (depth < 0.25 + (ba - 0.5) * 0.35) c.fillStyle = "#dc1f3a";
                        else if (depth < 0.65 + (ba - 0.5) * 0.35) c.fillStyle = "#a4162a";
                        else c.fillStyle = "#5c0c18";
                        c.fillRect(gx, gy, cell, cell);
                    }
                }

                // Printed clinical label
                const lx = bx + 14, ly = by + 16, lw = bw - 28, lh = 56;
                c.fillStyle = "#edece7";
                c.fillRect(lx, ly, lw, lh);
                c.fillStyle = "#dc1f3a";
                c.fillRect(lx + 4, ly + 4, 34, 24);
                c.fillStyle = "#0a0a0a";
                c.font = "bold 13px 'OpenMono Condensed Medium'";
                c.fillText(b.btype, lx + 11, ly + 21);
                c.fillText(b.title, lx + 44, ly + 18);
                c.fillStyle = "#5c0c18";
                c.font = "bold 10px monospace";
                c.fillText(b.available ? Math.round(pct * 100) + "%" : "N/A", lx + 44, ly + 29);

                // Mini barcode
                c.fillStyle = "#0a0a0a";
                let bcx = lx + 6;
                const widths = [2, 1, 3, 1, 2, 2, 1, 3, 1, 1, 2, 3, 1, 2, 1, 2, 3, 1, 2];
                for (let i = 0; i < widths.length && bcx < lx + lw - 8; i++) {
                    c.fillRect(bcx, ly + 36, widths[i], 14);
                    bcx += widths[i] + ((i + Math.round(b.seed)) % 2 ? 2 : 3);
                }

                // Bottom dual outlet ports & tubing
                c.fillStyle = "#a2a2a2";
                c.fillRect(bx + bw / 2 - 20, by + bh, 10, 9);
                c.fillRect(bx + bw / 2 + 10, by + bh, 10, 9);
                c.fillStyle = "#dc1f3a";
                c.fillRect(bx + bw / 2 - 17, by + bh + 9, 4, 12);
                c.fillStyle = "#262626";
                c.fillRect(bx + bw / 2 + 13, by + bh + 9, 4, 9);
            }
        }
        Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
            text: b.info
            color: Theme.text
            font { family: Theme.mono; pixelSize: 12; bold: true }
        }
    }

    Row {
        y: 42; anchors.horizontalCenter: parent.horizontalCenter; spacing: 26
        Bag {
            id: ramBag
            title: "RAM"; btype: "A+"
            available: Stats.memTotal > 0
            pct: Stats.mem
            info: available ? Stats.memUsed.toFixed(1) + " / " + Stats.memTotal.toFixed(1) + " GiB" : "Sampling"
            seed: 0.0
        }
        Bag {
            id: vramBag
            title: "VRAM"; btype: "O-"
            available: Stats.vramTotal > 0
            pct: available ? Stats.vramUsed / Stats.vramTotal : 0
            info: available ? Stats.vramUsed.toFixed(1) + " / " + Stats.vramTotal.toFixed(1) + " GiB" : "Unavailable"
            seed: 2.1
        }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
