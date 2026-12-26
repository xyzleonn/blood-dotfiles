import QtQuick
import qs

// 09 · ATMOSPHERE — Blood weather card with big Anton temp and 6-hour print bar forecast.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 340
    implicitHeight: 224

    readonly property var now: Weather.data?.current ?? null
    readonly property var forecast: Weather.hours.slice(0, 6)
    readonly property real maxT: {
        let m = -99;
        for (const h of forecast) if (h.temp > m) m = h.temp;
        return m > -90 ? m : 20;
    }
    readonly property real minT: {
        let m = 99;
        for (const h of forecast) if (h.temp < m) m = h.temp;
        return m < 90 ? m : 0;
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
        y: 80; width: parent.width; horizontalAlignment: Text.AlignHCenter
        text: !Weather.configured ? "SET LOCATION IN SETTINGS" : (Weather.error || "LOADING …").toUpperCase()
        color: Theme.muted; font { family: Theme.mono; pixelSize: 12 }
    }

    // Current temp hero
    Row {
        visible: root.now !== null
        y: 38; spacing: 14
        Icon { text: root.now ? Weather.icon(root.now.weather_code, root.now.is_day) : ""; size: 48; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
        Text { text: root.now ? Weather.deg(root.now.temperature_2m) : ""; color: Theme.text; font { family: "Anton"; pixelSize: 62 } }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: 2
            Text { width: 150; elide: Text.ElideRight; text: root.now ? Weather.text(root.now.weather_code).toUpperCase() : ""; color: "#edece7"; font { family: Theme.mono; pixelSize: 13; bold: true } }
            Text { text: "H " + Math.round(root.maxT) + "°  //  L " + Math.round(root.minT) + "°"; color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 11; bold: true } }
        }
    }

    // 6-hour forecast bars
    Row {
        visible: root.now !== null && root.forecast.length > 0
        y: 128; width: parent.width; height: 90
        Repeater {
            model: root.forecast
            Item {
                required property var modelData
                readonly property real norm: (modelData.temp - root.minT) / Math.max(1, root.maxT - root.minT)
                width: root.width / 6; height: 90
                Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Weather.deg(modelData.temp); color: "#edece7"; font { family: Theme.mono; pixelSize: 11; bold: true } }
                Rectangle {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: hrLabel.top; bottomMargin: 6 }
                    width: 18; height: Math.max(8, Math.round(12 + norm * 38))
                    color: index === 0 ? Theme.primary : "#2a2625"
                    Rectangle { width: parent.width; height: 2; color: index === 0 ? "#ff4057" : "#a2a2a2" }
                }
                Text { id: hrLabel; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: modelData.time; color: Theme.muted; font { family: Theme.mono; pixelSize: 10; bold: true } }
            }
        }
    }
    TapHandler { onTapped: if (!Weather.configured) UI.settings("Weather") }
}
