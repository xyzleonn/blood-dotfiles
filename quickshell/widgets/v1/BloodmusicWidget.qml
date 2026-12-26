import QtQuick
import qs

// 10 · VINYL — sharp Blood now-playing card with spinning vinyl disc & animated level bars.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 372
    implicitHeight: 158

    readonly property bool playing: Media.player?.isPlaying ?? false
    property real spin: 0
    property real tick: 0

    Timer {
        interval: 40; repeat: true; running: root.awake && root.playing
        onTriggered: {
            root.spin = (root.spin + 2.4) % 360;
            root.tick = (root.tick + 0.35) % (Math.PI * 2);
            bars.requestPaint();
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
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: root.playing ? "PLAYING" : "IDLE"; color: root.playing ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Cover art OR spinning vinyl disc
    Rectangle {
        x: 0; y: 40; width: 108; height: 108
        color: "#0a0a0a"; border { width: 1; color: Theme.outline }
        clip: true
        Image {
            id: cover
            anchors.fill: parent
            visible: status === Image.Ready
            source: Media.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(216, 216)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Canvas {
            visible: cover.status !== Image.Ready
            anchors.centerIn: parent; width: 92; height: 92
            rotation: root.spin
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.fillStyle = "#141312"; c.strokeStyle = "#3a3533"; c.lineWidth = 2;
                c.beginPath(); c.arc(46, 46, 42, 0, Math.PI * 2); c.fill(); c.stroke();
                c.strokeStyle = "#262422"; c.lineWidth = 1;
                for (let r = 22; r <= 36; r += 5) { c.beginPath(); c.arc(46, 46, r, 0, Math.PI * 2); c.stroke(); }
                // Red Blood label
                c.fillStyle = "#dc1f3a";
                c.beginPath(); c.arc(46, 46, 16, 0, Math.PI * 2); c.fill();
                // Marker notch so rotation is visible
                c.fillStyle = "#edece7";
                c.fillRect(44, 32, 4, 7);
                c.fillStyle = "#0a0a0a";
                c.beginPath(); c.arc(46, 46, 4, 0, Math.PI * 2); c.fill();
            }
        }
        BloodFrame { anchors.fill: parent; size: 8; frameColor: "transparent"; markColor: Theme.primary }
        TapHandler { onTapped: UI.toggle("player") }
    }

    // Info + waveform + controls
    Column {
        x: 124; y: 42; width: root.width - 124; spacing: 6
        Text { width: parent.width; elide: Text.ElideRight; text: Media.title || "NOTHING PLAYING"; color: Theme.text; font { family: "OpenMono Condensed Medium"; pixelSize: 18; bold: true } }
        Text { width: parent.width; elide: Text.ElideRight; text: (Media.artist || Media.player?.identity || "READY").toUpperCase(); color: Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }

        Canvas {
            id: bars
            width: parent.width; height: 22
            onPaint: {
                const c = getContext("2d");
                c.reset();
                const n = 22, gap = 3, bw = (width - (n - 1) * gap) / n;
                for (let i = 0; i < n; i++) {
                    const h = root.playing ? Math.max(3, (Math.sin(root.tick + i * 0.7) * 0.5 + 0.5) * 18 + (Math.cos(root.tick * 1.4 + i) * 0.5 + 0.5) * 4) : 3;
                    c.fillStyle = root.playing ? (i % 3 === 0 ? "#ff4057" : "#dc1f3a") : "#262626";
                    c.fillRect(i * (bw + gap), height - h, bw, h);
                }
            }
        }

        Row {
            spacing: 8
            Rectangle {
                width: 44; height: 30; color: "#131211"; border { width: 1; color: Theme.outline }
                Icon { anchors.centerIn: parent; text: "󰒮"; size: 16; color: Theme.text }
                TapHandler { onTapped: if (Media.player?.canGoPrevious) Media.player.previous() }
            }
            Rectangle {
                width: 64; height: 30; color: Theme.primary
                Icon { anchors.centerIn: parent; text: root.playing ? "󰏤" : "󰐊"; size: 18; color: Theme.ink }
                TapHandler { onTapped: if (Media.player?.canTogglePlaying) Media.player.togglePlaying() }
            }
            Rectangle {
                width: 44; height: 30; color: "#131211"; border { width: 1; color: Theme.outline }
                Icon { anchors.centerIn: parent; text: "󰒭"; size: 16; color: Theme.text }
                TapHandler { onTapped: if (Media.player?.canGoNext) Media.player.next() }
            }
        }
    }
}
