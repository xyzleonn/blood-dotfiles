import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick

// Dock of the pixel theme: the apps as slots of a game. Which ones is up to the settings (Bar), see Dock.qml.
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    anchors.bottom: true
    margins.bottom: 8
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 80
    exclusiveZone: 80
    color: "transparent"
    WlrLayershell.namespace: "rice-hotbar"

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 14
        Repeater {
            model: ScriptModel { objectProp: "id"; values: Dock.slots(Math.floor((bar.modelData.width - 40) / 78)).map((a, i) => ({ id: a?.id ?? ".empty" + i, app: a })) }
            MouseArea {
                id: slot
                required property var modelData
                required property int index
                readonly property var app: modelData.app
                readonly property var windows: Dock.windows(app)
                readonly property bool active: windows.includes(Hyprland.activeToplevel)
                width: 64; height: 64
                hoverEnabled: true
                enabled: app !== null
                cursorShape: moved ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                // dragging puts it in another slot
                property bool moved: false
                property bool quiet: false // it was dragged, so letting go is no click
                property real from: 0
                function finish(keep) { if (moved) { Dock.drop(keep); moved = false; } }
                onPressed: e => { quiet = false; from = mapToItem(row, e.x, e.y).x; }
                onPositionChanged: e => {
                    if (!(pressedButtons & Qt.LeftButton)) return;
                    const at = mapToItem(row, e.x, e.y).x;
                    if (!moved) {
                        if (Math.abs(at - from) < 10 || Dock.moving) return;
                        Dock.drag(app);
                        moved = quiet = true;
                    }
                    Dock.moveTo(Math.floor((at + row.spacing / 2) / (width + row.spacing)));
                }
                onReleased: finish(true)
                onCanceled: finish(false)
                Component.onDestruction: finish(false)
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                // the middle button opens another window
                onClicked: e => quiet ? null : e.button === Qt.RightButton ? UI.settings("Dock") : e.button === Qt.MiddleButton ? Apps.launch(app) : Dock.show(app)
                // white frame around the one in use
                Rectangle { visible: slot.active; anchors { fill: parent; margins: -4 } color: "#ffffff" }
                PixelBox { anchors.fill: parent; fill: slot.active ? "#ffe58a" : slot.containsMouse ? "#fffbe6" : Theme.surface }
                IconImage {
                    anchors { centerIn: parent; verticalCenterOffset: slot.pressed ? 2 : 0 }
                    visible: slot.app !== null
                    implicitSize: 40
                    source: slot.app ? Apps.icon(slot.app) : ""
                    // big pixels, like everything here
                    layer.enabled: true
                    layer.smooth: false
                    layer.textureSize: Qt.size(20, 20)
                }
                Label { visible: slot.index < Dock.most; x: 7; y: 3; text: slot.index + 1; size: 13; color: Theme.muted }
                Row {
                    anchors { right: parent.right; bottom: parent.bottom; margins: 8 }
                    spacing: 3
                    Repeater { model: Math.min(3, slot.windows.length); Rectangle { width: 6; height: 6; color: Theme.primary } }
                }
            }
        }
    }
}
