import Quickshell
import QtQuick

// Time and date of the blood theme on the wallpaper, print aesthetic:
// crisp monospace clock, blood drop mark, hairline rule, uppercase date.
Item {
    id: root
    property string screenName
    readonly property real f: Math.min(1.4, (parent?.parent?.width ?? 1920) / 1500)
    implicitWidth: Math.round(520 * f)
    implicitHeight: column.implicitHeight
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        id: column
        width: parent.width
        spacing: Math.round(12 * root.f)

        // Small stamped header row with the Blood drop mark
        Row {
            spacing: Math.round(10 * root.f)
            BloodDrop {
                size: Math.round(22 * root.f)
                color: Theme.primary
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                radius: 0
                color: Theme.primary
                width: stampText.implicitWidth + 14
                height: stampText.implicitHeight + 6
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    id: stampText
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
                font { family: "OpenMono Kinky"; pixelSize: Math.round(12 * root.f); letterSpacing: 1.2 }
            }
        }

        // Large crisp monospace clock
        Text {
            width: parent.width
            text: Qt.formatTime(clock.date, Config.s.clock24 ? "HH:mm" : "h:mm")
            color: Theme.text
            renderType: Text.CurveRendering
            font {
                family: "Anton"
                pixelSize: Math.round(156 * root.f)
                weight: Font.Normal
                letterSpacing: 1
            }
        }

        BloodRule { width: parent.width }

        Row {
            width: parent.width
            spacing: Math.round(16 * root.f)
            Text {
                text: "▸"
                color: Theme.primary
                font { family: Theme.mono; pixelSize: Math.round(15 * root.f); bold: true }
            }
            Text {
                text: Qt.locale("en_GB").toString(clock.date, "dddd, d MMMM yyyy").toUpperCase()
                color: Theme.muted
                font { family: "OpenMono Kinky"; pixelSize: Math.round(14 * root.f); letterSpacing: 1.6 }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UI.toggle("calendar", root.screenName, UI.placeOf(root))
    }
}
