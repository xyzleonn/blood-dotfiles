import QtQuick
import qs

// 12 · SWITCHBOARD — sharp 2x2 Blood toggle deck for Mute, DND, Night light & Awake.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 312
    implicitHeight: 162

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "12 · SWITCHBOARD"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "QUICK CTRL"; color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    component Tile: Rectangle {
        id: t
        property string icon
        property string label
        property string stateTxt
        property bool active: false
        signal triggered()
        width: (root.width - 10) / 2; height: 56
        color: active ? Theme.primary : (hv.hovered ? "#1d1d1d" : "#131211")
        border { width: active ? 0 : 1; color: hv.hovered ? Theme.primary : Theme.outline }
        Behavior on color { ColorAnimation { duration: 120 } }
        Row {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 10
            Icon { text: t.icon; size: 20; color: t.active ? Theme.ink : Theme.primary; anchors.verticalCenter: parent.verticalCenter }
            Column {
                spacing: 1
                Text { text: t.label; color: t.active ? Theme.ink : Theme.text; font { family: "OpenMono Condensed Medium"; pixelSize: 13; bold: true; letterSpacing: 0.8 } }
                Text { text: t.stateTxt; color: t.active ? "#2e080e" : Theme.muted; font { family: Theme.mono; pixelSize: 10; bold: true } }
            }
        }
        HoverHandler { id: hv; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: t.triggered() }
    }

    Grid {
        y: 40; columns: 2; spacing: 10
        Tile {
            icon: Audio.icon(Audio.volume, Audio.muted)
            label: "AUDIO"
            stateTxt: Audio.muted ? "MUTED" : Math.round(Audio.volume * 100) + "%"
            active: Audio.muted
            onTriggered: Audio.toggleMute(Audio.sink)
        }
        Tile {
            icon: Notifs.dnd ? "󰂛" : "󰂚"
            label: "DND"
            stateTxt: Notifs.dnd ? "SILENT" : "ACTIVE"
            active: Notifs.dnd
            onTriggered: Notifs.dnd = !Notifs.dnd
        }
        Tile {
            icon: "󰖔"
            label: "NIGHT"
            stateTxt: Night.active ? "ON" : "OFF"
            active: Night.active
            onTriggered: Night.toggle()
        }
        Tile {
            icon: "󰅶"
            label: "AWAKE"
            stateTxt: Awake.on ? "HELD" : "AUTO"
            active: Awake.on
            onTriggered: Awake.toggle()
        }
    }
}
