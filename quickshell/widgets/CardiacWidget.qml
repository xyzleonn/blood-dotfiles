import QtQuick
import qs

// 02 · CARDIAC — Bayer-dithered pixel heart pumping at a BPM driven by GPU/CPU load.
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

    readonly property string source: Stats.gpu >= 0 ? "GPU" : "CPU"
    readonly property real load: source === "GPU" ? Stats.gpu : Stats.cpuReady ? Stats.cpu : -1
    readonly property int bpm: load < 0 ? 0 : Math.round(62 + load * 106)
    property real beatPhase: 0
    readonly property real pulseScale: {
        const p = beatPhase;
        if (p < 0.14) return 1 + Math.sin(p / 0.14 * Math.PI) * 0.13;
        if (p > 0.22 && p < 0.36) return 1 + Math.sin((p - 0.22) / 0.14 * Math.PI) * 0.07;
        return 1;
    }

    FrameAnimation {
        running: root.awake && root.bpm > 0
        onTriggered: root.beatPhase = (root.beatPhase + root.bpm * frameTime / 60) % 1;
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "02 · CARDIAC"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "SIMULATED HEART RATE"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Bayer-dithered pixel heart
    Canvas {
        id: heart
        x: 6; y: 40; width: 148; height: 134
        transform: Scale { origin.x: 74; origin.y: 67; xScale: root.pulseScale; yScale: root.pulseScale }
        onPaint: {
            const c = getContext("2d");
            const cell = 4, gw = 36, gh = 32;
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            for (let gy = 0; gy < gh; gy++) {
                const py = -(gy / (gh - 1) * 2.5 - 1.28);
                for (let gx = 0; gx < gw; gx++) {
                    const px = (gx / (gw - 1) * 2.6 - 1.3);
                    const v = Math.pow(px * px + py * py - 1, 3) - px * px * py * py * py;
                    if (v <= 0) {
                        const b = bayer[gy % 4][gx % 4];
                        const l = Math.min(1, Math.max(0, 0.55 - px * 0.45 + py * 0.35));
                        if (l > 0.84 && b < 0.7) c.fillStyle = "#edece7";
                        else if (l > 0.62 + (b - 0.5) * 0.28) c.fillStyle = "#ff4057";
                        else if (l > 0.36 + (b - 0.5) * 0.28) c.fillStyle = "#dc1f3a";
                        else if (l > 0.16 + (b - 0.5) * 0.24) c.fillStyle = "#5c0c18";
                        else c.fillStyle = "#2e080e";
                        c.fillRect(2 + gx * cell, 2 + gy * cell, cell - 1, cell - 1);
                    }
                }
            }
        }
    }

    // Telemetry
    Column {
        x: 174; y: 46; width: root.width - 174; spacing: 5
        Row {
            spacing: 8
            Text { text: root.bpm > 0 ? root.bpm : "—"; color: Theme.text; font { family: "Anton"; pixelSize: 48 } }
            Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 10; text: "BPM"; color: Theme.primary; font { family: "OpenMono Condensed Medium"; pixelSize: 18; bold: true } }
        }
        Rectangle { width: parent.width; height: 1; color: Theme.outline }
        Text { text: root.source + " LOAD  " + (root.load >= 0 ? Math.round(root.load * 100) + "%" : "SAMPLING"); color: Theme.text; font { family: Theme.mono; pixelSize: 13; bold: true } }
        Text { text: "62–168 BPM AT 0–100%"; color: Theme.muted; font { family: Theme.mono; pixelSize: 11 } }
        Text { visible: Stats.gpuTemp > 0; text: "GPU TEMP  " + Stats.gpuTemp + "°C"; color: Stats.gpuTemp > 78 ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 13; bold: true } }
        Text { visible: Stats.watts > 0; text: "GPU POWER  " + Math.round(Stats.watts) + "W"; color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 13; bold: true } }
    }

    // Paint a repeating trace once and move it with the heartbeat.
    Item {
        y: 194; width: root.width; height: 36; clip: true
        Canvas {
            readonly property real period: parent.width / 3
            x: (root.beatPhase - 1) * period
            width: parent.width + period; height: parent.height
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.strokeStyle = "#dc1f3a";
                c.lineWidth = 2;
                c.beginPath();
                c.moveTo(0, 20);
                for (let i = 0; i < 4; i++) {
                    const start = i * period;
                    c.lineTo(start + period * 0.32, 20);
                    c.lineTo(start + period * 0.32, 7);
                    c.lineTo(start + period * 0.38, 7);
                    c.lineTo(start + period * 0.38, 29);
                    c.lineTo(start + period * 0.44, 29);
                    c.lineTo(start + period * 0.44, 16);
                    c.lineTo(start + period * 0.49, 16);
                    c.lineTo(start + period * 0.49, 20);
                    c.lineTo(start + period, 20);
                }
                c.stroke();
            }
        }
    }
    TapHandler { onTapped: UI.toggle("resources") }
}
