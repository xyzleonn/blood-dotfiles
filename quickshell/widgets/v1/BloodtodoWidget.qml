import QtQuick
import qs

// 11 · CHECKLIST — Blood stamped to-do list with sharp clickable checkboxes.
Column {
    id: root
    property var widget
    property bool awake: false
    width: 312
    spacing: 8
    Component.onCompleted: Todos.refresh()

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "11 · CHECKLIST"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: Todos.open.length + " OPEN"; color: Todos.open.length > 0 ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { width: parent.width; height: 1; color: Theme.outline }

    Text {
        visible: Todos.open.length === 0
        width: parent.width; height: 36; verticalAlignment: Text.AlignVCenter
        text: "▸ ALL CLEAR // NOTHING PENDING"
        color: Theme.muted; font { family: Theme.mono; pixelSize: 12 }
    }

    Repeater {
        model: Todos.open.slice(0, 7)
        Column {
            required property var modelData
            width: root.width; spacing: 0
            Item {
                width: parent.width; height: 30
                Rectangle {
                    id: box
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14; height: 14
                    color: over.hovered ? Theme.primary : "transparent"
                    border { width: 1; color: over.hovered ? Theme.primary : "#a2a2a2" }
                }
                Text {
                    x: 24; width: parent.width - 24; height: parent.height
                    verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
                    text: modelData.text
                    color: over.hovered ? Theme.text : "#edece7"
                    font { family: Theme.mono; pixelSize: 12 }
                }
                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: Todos.toggle(modelData) }
            }
            Rectangle { width: parent.width; height: 1; color: "#1d1d1d" }
        }
    }
    Text {
        visible: Todos.open.length > 7
        text: "+ " + (Todos.open.length - 7) + " MORE"
        color: Theme.primary; font { family: Theme.mono; pixelSize: 11; bold: true }
    }
}
