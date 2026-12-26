import QtQuick
import qs

// 12 · SWITCHES V2 — tactile hardware toggle bank with corner screws, LED strips & rocker switches.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 340
    implicitHeight: 208

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "12 · SWITCHES"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "CTRL PANEL"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    component RockerTile: Rectangle {
        id: t
        property string label
        property string stateTxt
        property bool active: false
        signal triggered()
        width: (root.width - 12) / 2; height: 78
        color: active ? "#161011" : "#0a0a0a"
        border { width: 2; color: active ? Theme.primary : (hv.hovered ? "#a2a2a2" : Theme.outline) }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        // Mounting screws
        Rectangle { x: 6; y: 6; width: 4; height: 4; color: Theme.muted }
        Rectangle { x: parent.width - 10; y: 6; width: 4; height: 4; color: Theme.muted }
        // Top LED bar
        Rectangle { x: 18; y: 6; width: parent.width - 36; height: 4; color: t.active ? "#ff4057" : "#1d1d1d" }

        Column {
            x: 14; y: 24; spacing: 3
            Text { text: t.label; color: Theme.text; font { family: "OpenMono Condensed Medium"; pixelSize: 17; bold: true; letterSpacing: 0.8 } }
            Text { text: t.stateTxt; color: t.active ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
        }

        // Physical rocker switch
        Rectangle {
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter; verticalCenterOffset: 4 }
            width: 26; height: 42
            color: "#181615"; border { width: 1; color: Theme.muted }
            Rectangle {
                x: 3; width: 20; height: 17
                y: t.active ? 3 : 22
                color: t.active ? "#ff4057" : "#403c3a"
                Behavior on y { NumberAnimation { duration: 100 } }
                Rectangle { visible: t.active; x: 3; y: 5; width: 14; height: 1; color: Theme.ink }
                Rectangle { visible: t.active; x: 3; y: 10; width: 14; height: 1; color: Theme.ink }
            }
        }
        HoverHandler { id: hv; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: t.triggered() }
    }

    Grid {
        y: 40; columns: 2; spacing: 12
        RockerTile {
            label: "AUDIO"
            stateTxt: Audio.muted ? "MUTED" : Math.round(Audio.volume * 100) + "%"
            active: Audio.muted
            onTriggered: Audio.toggleMute(Audio.sink)
        }
        RockerTile {
            label: "DND"
            stateTxt: Notifs.dnd ? "SILENT" : "ACTIVE"
            active: Notifs.dnd
            onTriggered: Notifs.dnd = !Notifs.dnd
        }
        RockerTile {
            label: "NIGHT"
            stateTxt: Night.active ? "ACTIVE" : "OFF"
            active: Night.active
            onTriggered: Night.toggle()
        }
        RockerTile {
            label: "AWAKE"
            stateTxt: Awake.on ? "HELD" : "AUTO"
            active: Awake.on
            onTriggered: Awake.toggle()
        }
    }
}
