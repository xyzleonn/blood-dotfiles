import Quickshell
import QtQuick

// Default Blood wallpaper clock styled directly after the Blood banner & widget cards.
// Automatically hides when a Clock or Chrono widget is placed on this screen.
Rectangle {
    id: root
    property string screenName
    implicitWidth: 448
    implicitHeight: 214
    radius: 0
    color: Qt.rgba(16 / 255, 15 / 255, 14 / 255, 0.90)

    SystemClock { id: clock; precision: SystemClock.Seconds }

    function isoWeek(d) {
        const dt = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        dt.setUTCDate(dt.getUTCDate() + 4 - (dt.getUTCDay() || 7));
        const yearStart = new Date(Date.UTC(dt.getUTCFullYear(), 0, 1));
        return Math.ceil((((dt - yearStart) / 86400000) + 1) / 7);
    }

    // Matching Blood card border & red corner crop marks
    BloodFrame { anchors.fill: parent; size: 16; frameColor: "#2e2c2a"; markColor: Theme.primary }

    Column {
        anchors { fill: parent; margins: 20 }
        spacing: 12

        // Stamped header row
        Item {
            width: parent.width; height: 22
            Rectangle {
                color: Theme.primary
                width: tagTxt.implicitWidth + 16; height: 22
                Text {
                    id: tagTxt
                    anchors.centerIn: parent
                    text: "LOCAL TIME"
                    color: Theme.ink
                    font { family: "OpenMono Condensed Medium"; pixelSize: 12; bold: true; letterSpacing: 1.4 }
                }
            }
            Text {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: "WK " + String(root.isoWeek(clock.date)).padStart(2, "0") + " // " + clock.date.getFullYear()
                color: Theme.muted
                font { family: Theme.mono; pixelSize: 12; bold: true; letterSpacing: 1.0 }
            }
        }

        Rectangle { width: parent.width; height: 1; color: "#262626" }

        // Main time row + compact Bayer-dithered drop badge
        Item {
            width: parent.width; height: 94

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Text {
                    text: Config.s.clock24 ? Qt.formatTime(clock.date, "HH") : String((clock.date.getHours() % 12) || 12).padStart(2, "0")
                    color: Theme.text; font { family: "Anton"; pixelSize: 82 }
                }
                Text {
                    text: ":"
                    color: "#ff4057"; font { family: "Anton"; pixelSize: 82 }
                    opacity: clock.date.getSeconds() % 2 === 0 ? 1.0 : 0.30
                    Behavior on opacity { NumberAnimation { duration: 140 } }
                }
                Text {
                    text: Qt.formatTime(clock.date, "mm")
                    color: Theme.text; font { family: "Anton"; pixelSize: 82 }
                }
                Column {
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 16; leftPadding: 4; spacing: 2
                    Text { text: Qt.formatTime(clock.date, "ss"); color: "#ff4057"; font { family: "OpenMono Condensed Medium"; pixelSize: 22; bold: true } }
                    Text { text: Config.s.clock24 ? "24H" : Qt.formatTime(clock.date, "AP"); color: "#d1bc8c"; font { family: Theme.mono; pixelSize: 10; bold: true } }
                }
            }

            // Right mini Bayer-dithered Blood drop readout
            Canvas {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: 48; height: 60
                onPaint: {
                    const c = getContext("2d");
                    const bayer = [[0, 0.5, 0.125, 0.625], [0.75, 0.25, 0.875, 0.375], [0.1875, 0.6875, 0.0625, 0.5625], [0.9375, 0.4375, 0.8125, 0.3125]];
                    c.reset();
                    const cx = 24, cy = 32;
                    for (let gy = -24; gy <= 22; gy += 3) {
                        for (let gx = -18; gx <= 18; gx += 3) {
                            const u = gx / 18.0, v = (gy - 4) / 18.0;
                            const inside = (gy >= 2 && u * u + v * v <= 0.94) || (gy < 2 && gy >= -24 && Math.abs(gx) <= (gy + 24) * 0.68);
                            if (!inside) continue;
                            const ba = bayer[(Math.abs(cy + gy) / 3 | 0) % 4][(Math.abs(cx + gx) / 3 | 0) % 4];
                            c.fillStyle = (gx < -4 && gy < 6 && ba < 0.72) ? "#edece7" : (gx < 2 ? "#ff4057" : (ba < 0.78 ? "#dc1f3a" : "#5c0c18"));
                            c.fillRect(cx + gx, cy + gy, 2.5, 2.5);
                        }
                    }
                }
            }
        }

        // Seconds sweep bar
        Rectangle {
            width: parent.width; height: 3; color: "#1d1d1d"
            Rectangle {
                height: 3; color: Theme.primary
                width: parent.width * ((clock.date.getSeconds() + 1) / 60.0)
                Behavior on width { NumberAnimation { duration: 220 } }
            }
        }

        // Date footer
        Row {
            width: parent.width; spacing: 8
            Text { text: "▸"; color: Theme.primary; font { family: Theme.mono; pixelSize: 12; bold: true } }
            Text {
                text: Qt.locale("en_GB").toString(clock.date, "dddd, d MMMM yyyy").toUpperCase()
                color: "#edece7"; font { family: Theme.mono; pixelSize: 12; bold: true; letterSpacing: 1.2 }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UI.toggle("calendar", root.screenName, UI.placeOf(root))
    }
}
