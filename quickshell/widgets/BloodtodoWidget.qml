import QtQuick
import qs

// 11 · CHECKLIST V2 — medical specimen log clipboard with top clamp & priority badges.
Column {
    id: root
    property var widget
    property bool awake: false
    width: 340
    spacing: 0
    Component.onCompleted: Todos.refresh()

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "11 · CHECKLIST"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: "SPECIMEN LOG // " + Todos.open.length; color: Todos.open.length > 0 ? "#ff4057" : Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
    }
    Rectangle { width: parent.width; height: 1; color: Theme.outline }
    Item { width: 1; height: 8 }

    // Steel clipboard clamp
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 88; height: 14; color: "#2a2826"; border { width: 1; color: "#edece7" }
        Rectangle { anchors.centerIn: parent; width: 38; height: 6; color: Theme.primary }
    }

    // Inner ruled sheet
    Rectangle {
        width: parent.width
        height: Math.max(54, logCol.implicitHeight + 16)
        color: "#0a0a0a"; border { width: 2; color: Theme.outline }
        Column {
            id: logCol
            x: 12; y: 8; width: parent.width - 24; spacing: 0
            Text {
                visible: Todos.open.length === 0
                width: parent.width; height: 36; verticalAlignment: Text.AlignVCenter
                text: "▸ ALL CLEAR // ZERO PENDING"
                color: Theme.muted; font { family: Theme.mono; pixelSize: 12 }
            }
            Repeater {
                model: Todos.open.slice(0, 6)
                Column {
                    required property var modelData
                    required property int index
                    width: logCol.width; spacing: 0
                    Item {
                        width: parent.width; height: 34
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 14; height: 14
                            color: hv.hovered ? Theme.primary : "transparent"
                            border { width: 1; color: hv.hovered ? Theme.primary : "#edece7" }
                        }
                        Text {
                            x: 24; width: parent.width - 52; height: parent.height
                            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
                            text: modelData.text
                            color: hv.hovered ? Theme.text : "#edece7"
                            font { family: Theme.mono; pixelSize: 12; bold: index === 0 }
                        }
                        Rectangle {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: 20; height: 18
                            color: index === 0 ? Theme.primary : "#1d1d1d"
                            Text { anchors.centerIn: parent; text: index === 0 ? "!" : "·"; color: index === 0 ? Theme.ink : Theme.muted; font { family: Theme.mono; pixelSize: 11; bold: true } }
                        }
                        HoverHandler { id: hv; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Todos.toggle(modelData) }
                    }
                    Rectangle { width: parent.width; height: 1; color: "#1d1d1d" }
                }
            }
        }
    }
}
