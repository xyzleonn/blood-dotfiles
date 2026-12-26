import Quickshell
import QtQuick
import qs

// 08 · CALENDAR — sharp editorial monthly print grid with solid Blood stamp on today.
Item {
    id: root
    property var widget
    property bool awake: false
    width: 312
    implicitHeight: 260

    SystemClock { id: clock; precision: SystemClock.Hours }

    readonly property int year: clock.date.getFullYear()
    readonly property int month: clock.date.getMonth()
    readonly property int today: clock.date.getDate()
    readonly property int firstOffset: (new Date(year, month, 1).getDay() + 6) % 7 // Mon = 0
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property var cells: {
        const list = [];
        for (let i = 0; i < firstOffset; i++) list.push(0);
        for (let d = 1; d <= daysInMonth; d++) list.push(d);
        while (list.length % 7 !== 0) list.push(0);
        return list;
    }

    // Header
    Row {
        width: parent.width; height: 24
        Rectangle {
            color: Theme.primary; width: tag.implicitWidth + 14; height: 20
            Text { id: tag; anchors.centerIn: parent; text: "08 · CALENDAR"; color: Theme.ink; font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.0 } }
        }
        Item { width: Math.max(8, parent.width - tag.implicitWidth - 14 - hdr.implicitWidth); height: 1 }
        Text { id: hdr; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale("en_GB").toString(clock.date, "MMM yyyy").toUpperCase(); color: Theme.muted; font { family: Theme.mono; pixelSize: 12; bold: true } }
    }
    Rectangle { y: 28; width: parent.width; height: 1; color: Theme.outline }

    // Weekday row
    Row {
        y: 40; width: parent.width
        Repeater {
            model: ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
            Text {
                required property string modelData
                required property int index
                width: root.width / 7; height: 22
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                text: modelData
                color: index >= 5 ? Theme.primary : Theme.muted
                font { family: Theme.mono; pixelSize: 11; bold: true; letterSpacing: 1.0 }
            }
        }
    }
    Rectangle { y: 64; width: parent.width; height: 1; color: "#1d1d1d" }

    // Days grid
    Grid {
        y: 72; width: parent.width; columns: 7
        Repeater {
            model: root.cells
            Item {
                required property int modelData
                required property int index
                readonly property bool isToday: modelData === root.today
                readonly property bool weekend: (index % 7) >= 5
                width: root.width / 7; height: 30
                Rectangle {
                    anchors { fill: parent; margins: 2 }
                    color: parent.isToday ? Theme.primary : "transparent"
                    border { width: parent.modelData > 0 && !parent.isToday && parent.weekend ? 1 : 0; color: "#2e1519" }
                    Text {
                        anchors.centerIn: parent
                        visible: parent.parent.modelData > 0
                        text: String(parent.parent.modelData).padStart(2, "0")
                        color: parent.parent.isToday ? Theme.ink : (parent.parent.weekend ? "#edece7" : Theme.muted)
                        font { family: Theme.mono; pixelSize: 12; bold: parent.parent.isToday }
                    }
                }
            }
        }
    }
    TapHandler { onTapped: UI.toggle("calendar") }
}
