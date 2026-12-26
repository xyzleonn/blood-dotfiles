import Quickshell
import QtQuick

// Minimal reworked Blood wallpaper clock — automatically hidden when a Clock or Chrono widget is placed on this screen.
Item {
    id: root
    property string screenName
    readonly property real f: Math.min(1.25, (parent?.parent?.width ?? 1920) / 1550)
    implicitWidth: Math.round(460 * f)
    implicitHeight: column.implicitHeight
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        id: column
        width: parent.width
        spacing: Math.round(10 * root.f)

        // Subtle stamped tag header
        Row {
            spacing: Math.round(10 * root.f)
            BloodDrop { size: Math.round(18 * root.f); detailed: true; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
            Rectangle {
                color: Theme.primary
                width: tagTxt.implicitWidth + 14
                height: tagTxt.implicitHeight + 5
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    id: tagTxt
                    anchors.centerIn: parent
                    text: "LOCAL TIME"
                    color: Theme.ink
                    font { family: "OpenMono Condensed Medium"; pixelSize: Math.round(11 * root.f); bold: true; letterSpacing: 1.4 }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.locale("en_GB").toString(clock.date, "ddd").toUpperCase()
                color: Theme.muted
                font { family: Theme.mono; pixelSize: Math.round(12 * root.f); bold: true; letterSpacing: 1.2 }
            }
        }

        // Anton clock with crisp offset deep-crimson halftone shadow
        Item {
            width: parent.width
            height: mainTime.implicitHeight
            Text {
                x: Math.round(5 * root.f); y: Math.round(5 * root.f)
                text: Qt.formatTime(clock.date, Config.s.clock24 ? "HH:mm" : "h:mm")
                color: "#32080f"
                font { family: "Anton"; pixelSize: Math.round(142 * root.f) }
            }
            Text {
                id: mainTime
                text: Qt.formatTime(clock.date, Config.s.clock24 ? "HH:mm" : "h:mm")
                color: Theme.text
                font { family: "Anton"; pixelSize: Math.round(142 * root.f) }
            }
        }

        BloodRule { width: Math.round(360 * root.f) }

        Row {
            spacing: Math.round(10 * root.f)
            Text { text: "▸"; color: Theme.primary; font { family: Theme.mono; pixelSize: Math.round(14 * root.f); bold: true } }
            Text {
                text: Qt.locale("en_GB").toString(clock.date, "dddd, d MMMM yyyy").toUpperCase()
                color: Theme.muted
                font { family: Theme.mono; pixelSize: Math.round(13 * root.f); bold: true; letterSpacing: 1.4 }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UI.toggle("calendar", root.screenName, UI.placeOf(root))
    }
}
