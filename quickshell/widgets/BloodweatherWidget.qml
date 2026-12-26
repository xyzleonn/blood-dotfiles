import QtQuick
import qs

// 09 · ATMOSPHERE V2 — Bayer-dithered radar weather orb + live 6-hour print bars.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 372
    implicitHeight: 238

    readonly property var now: Weather.data?.current ?? null
    readonly property var forecast: Weather.hours.slice(0, 6)
    readonly property real maxT: { let m = -99; for (const h of forecast) if (h.temp > m) m = h.temp; return m > -90 ? m : 20; }
    readonly property real minT: { let m = 99; for (const h of forecast) if (h.temp < m) m = h.temp; return m < 90 ? m : 0; }
    property real sweep: 0

    Timer {
        interval: 60; repeat: true; running: root.awake
        onTriggered: {
            root.sweep = (root.sweep + 0.06) % (Math.PI * 2);
            radar.requestPaint();
        }
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "09 · ATMOSPHERE"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: (Config.s.placeName || "UNSET").toUpperCase(); color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    Text {
        visible: !root.now
        y: 100; width: parent.width; horizontalAlignment: Text.AlignHCenter
        text: !Weather.configured ? "SET LOCATION IN SETTINGS" : (Weather.error || "LOADING …").toUpperCase()
        color: Theme.muted; font { family: Theme.mono; pixelSize: 12 }
    }

    // Bayer radar scope
    Canvas {
        id: radar
        visible: root.now !== null
        x: 0; y: 40; width: 124; height: 124
        onPaint: {
            const c = getContext("2d");
            const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
            c.reset();
            c.fillStyle = "#0a0a0a"; c.strokeStyle = "#2e2c2a"; c.lineWidth = 2;
            c.fillRect(0, 0, width, height); c.strokeRect(1, 1, width - 2, height - 2);
            const cx = width / 2, cy = height / 2;
            c.strokeStyle = "#261c1c"; c.lineWidth = 1;
            for (const rr of [22, 40, 56]) { c.beginPath(); c.arc(cx, cy, rr, 0, Math.PI * 2); c.stroke(); }
            c.beginPath(); c.moveTo(cx, 4); c.lineTo(cx, height - 4); c.moveTo(4, cy); c.lineTo(width - 4, cy); c.stroke();
            const orb = 32;
            for (let gy = -orb; gy <= orb; gy += 3) {
                for (let gx = -orb; gx <= orb; gx += 3) {
                    const dist = Math.hypot(gx, gy);
                    if (dist > orb) continue;
                    const lum = 1.0 - Math.pow(dist / orb, 1.4) - (gx / orb) * 0.25 + (gy / orb) * 0.15;
                    const ba = bayer[(Math.abs(Math.round(cy + gy)) / 3 | 0) % 4][(Math.abs(Math.round(cx + gx)) / 3 | 0) % 4];
                    c.fillStyle = (lum > 0.84 && ba < 0.7) ? "#edece7" : (lum > 0.58 + (ba - 0.5) * 0.3 ? "#ff4057" : (lum > 0.28 + (ba - 0.5) * 0.3 ? "#dc1f3a" : "#5c0c18"));
                    c.fillRect(cx + gx, cy + gy, 2.6, 2.6);
                }
            }
            c.strokeStyle = "#edece7"; c.lineWidth = 1.8;
            c.beginPath(); c.moveTo(cx, cy); c.lineTo(cx + Math.cos(root.sweep) * 52, cy + Math.sin(root.sweep) * 52); c.stroke();
        }
    }

    // Telemetry
    Column {
        visible: root.now !== null
        x: 142; y: 42; width: root.width - 142; spacing: 5
        Row {
            spacing: 12
            Text { text: root.now ? Weather.deg(root.now.temperature_2m) : ""; color: Theme.text; font { family: "Anton"; pixelSize: 56 } }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Text { width: 140; elide: Text.ElideRight; text: root.now ? Weather.text(root.now.weather_code).toUpperCase() : ""; color: "#ff4057"; font { family: Theme.mono; pixelSize: 12; bold: true } }
                Text { text: "H " + Math.round(root.maxT) + "° // L " + Math.round(root.minT) + "°"; color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 11; bold: true } }
            }
        }
        Rectangle { width: parent.width; height: 1; color: Theme.outline }
        Text { visible: root.now?.wind_speed_10m !== undefined; text: "▸ WIND    " + Math.round(root.now?.wind_speed_10m ?? 0) + " KM/H"; color: "#edece7"; font { family: Theme.mono; pixelSize: 11; bold: true } }
        Text { visible: root.now?.relative_humidity_2m !== undefined; text: "▸ HUMID   " + Math.round(root.now?.relative_humidity_2m ?? 0) + "%"; color: Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
    }

    // 6-hour print bars
    Row {
        visible: root.now !== null && root.forecast.length > 0
        y: 176; width: parent.width; height: 58; spacing: 8
        Repeater {
            model: root.forecast
            Item {
                required property var modelData
                required property int index
                readonly property real norm: (modelData.temp - root.minT) / Math.max(1, root.maxT - root.minT)
                width: (root.width - 40) / 6; height: 58
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: hrLbl.top; bottomMargin: 4 }
                    height: Math.max(10, Math.round(10 + norm * 30))
                    color: index === 0 ? Theme.primary : "#3a0c14"
                    border { width: 1; color: index === 0 ? "#ff4057" : Theme.outline }
                }
                Text { id: hrLbl; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: modelData.time.slice(0, 2) + "h"; color: Theme.muted; font { family: Theme.mono; pixelSize: 10; bold: true } }
            }
        }
    }
    TapHandler { onTapped: if (!Weather.configured) UI.settings("Weather") }
}
