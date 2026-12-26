import QtQuick
import qs

// 10 · VINYL V2 — Bayer-dithered spinning turntable, tonearm & segmented VU matrix.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 372
    implicitHeight: 204

    readonly property bool playing: Media.player?.isPlaying ?? false
    onPlayingChanged: vu.requestPaint()
    property real spin: 0
    property real tick: 0

    Timer {
        interval: 40; repeat: true; running: root.awake && root.playing
        onTriggered: {
            root.spin = (root.spin + 3.0) % 360;
            root.tick = (root.tick + 0.35) % (Math.PI * 2);
            vu.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "10 · VINYL"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: root.playing ? "PLAYING // 33 RPM" : "IDLE"; color: root.playing ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Deck box with spinning Bayer vinyl + mechanical tonearm
    Rectangle {
        x: 0; y: 40; width: 152; height: 152
        color: "#0a0a0a"; border { width: 2; color: Theme.outline }
        clip: true
        Image {
            id: cover
            anchors.fill: parent
            visible: status === Image.Ready
            source: Media.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(304, 304)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Canvas {
            visible: cover.status !== Image.Ready
            x: 10; y: 18; width: 116; height: 116
            rotation: root.spin
            onPaint: {
                const c = getContext("2d");
                const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
                c.reset();
                const cx = 58, cy = 58, vr = 54;
                for (let gy = -vr; gy <= vr; gy += 3) {
                    for (let gx = -vr; gx <= vr; gx += 3) {
                        const dist = Math.hypot(gx, gy);
                        if (dist > vr) continue;
                        if (dist < 5) c.fillStyle = "#0a0a0a";
                        else if (dist < 20) c.fillStyle = (gx + gy > -4) ? "#dc1f3a" : "#ff4057";
                        else {
                            const groove = Math.sin(dist * 0.9) * 0.5 + 0.5;
                            const sheen = Math.exp(-Math.pow((gx - gy * 0.8) / 22.0, 2)) * 0.45;
                            const lum = groove * 0.25 + sheen;
                            const ba = bayer[(Math.abs(cy + gy) / 3 | 0) % 4][(Math.abs(cx + gx) / 3 | 0) % 4];
                            c.fillStyle = lum > 0.48 + (ba - 0.5) * 0.25 ? "#5c5652" : (lum > 0.22 ? "#282424" : "#121010");
                        }
                        c.fillRect(cx + gx, cy + gy, 2.6, 2.6);
                    }
                }
            }
        }
        // Tonearm
        Canvas {
            visible: cover.status !== Image.Ready
            anchors.fill: parent
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.fillStyle = "#2a2826"; c.strokeStyle = "#edece7"; c.lineWidth = 1;
                c.fillRect(128, 10, 14, 14); c.strokeRect(128, 10, 14, 14);
                c.strokeStyle = "#edece7"; c.lineWidth = 2.5;
                c.beginPath(); c.moveTo(135, 17); c.lineTo(100, 92); c.stroke();
                c.fillStyle = "#ff4057";
                c.fillRect(94, 88, 11, 8);
            }
        }
        TapHandler { onTapped: UI.toggle("player") }
    }

    // Track info + VU matrix + transport
    Column {
        x: 168; y: 42; width: root.width - 168; spacing: 8
        Text { width: parent.width; elide: Text.ElideRight; text: (Media.title || "NOTHING PLAYING").toUpperCase(); color: Theme.text; font { family: "OpenMono Condensed Medium"; pixelSize: 18; bold: true } }
        Text { width: parent.width; elide: Text.ElideRight; text: (Media.artist || Media.player?.identity || "READY").toUpperCase(); color: "#ff4057"; font { family: Theme.mono; pixelSize: 11; bold: true } }

        Canvas {
            id: vu
            width: parent.width; height: 60
            onPaint: {
                const c = getContext("2d");
                c.reset();
                const cols = 14, rows = 8, gap = 4, bw = (width - (cols - 1) * gap) / cols;
                for (let i = 0; i < cols; i++) {
                    const on = root.playing ? Math.round(2 + (Math.sin(root.tick + i * 0.85) * 0.5 + 0.5) * 6) : 1;
                    for (let j = 0; j < rows; j++) {
                        const y = height - (j + 1) * 7;
                        c.fillStyle = j < on ? (j === 7 ? "#edece7" : (j >= 5 ? "#ff4057" : "#dc1f3a")) : "#1d1d1d";
                        c.fillRect(i * (bw + gap), y, bw, 5);
                    }
                }
            }
        }

        Row {
            spacing: 8
            Rectangle {
                width: 48; height: 32; color: "#131211"; border { width: 1; color: Theme.outline }
                Icon { anchors.centerIn: parent; text: "󰒮"; size: 16; color: Theme.text }
                TapHandler { onTapped: if (Media.player?.canGoPrevious) Media.player.previous() }
            }
            Rectangle {
                width: 72; height: 32; color: Theme.primary
                Icon { anchors.centerIn: parent; text: root.playing ? "󰏤" : "󰐊"; size: 18; color: Theme.ink }
                TapHandler { onTapped: if (Media.player?.canTogglePlaying) Media.player.togglePlaying() }
            }
            Rectangle {
                width: 48; height: 32; color: "#131211"; border { width: 1; color: Theme.outline }
                Icon { anchors.centerIn: parent; text: "󰒭"; size: 16; color: Theme.text }
                TapHandler { onTapped: if (Media.player?.canGoNext) Media.player.next() }
            }
        }
    }
}
