import Quickshell
import Quickshell.Wayland
import QtQuick

// Workspaces of the blood theme as stamped marks at the bottom of the free desktop.
// Once windows cover the desktop, they move into the bar.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    readonly property bool dockAtBottom: Dock.shown && Dock.side === "bottom"
    visible: !Spaces.covered(modelData.name) && !dockAtBottom
    anchors.bottom: true
    margins.bottom: 24
    implicitWidth: Math.max(260, row.implicitWidth + 32)
    implicitHeight: 54
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "rice-blood-stamps"

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => Spaces.step(win.modelData.name, e.angleDelta.y > 0 ? -1 : 1)
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Repeater {
            model: ScriptModel { values: Spaces.shown(win.modelData.name, 4); objectProp: "id" }
            MouseArea {
                id: spot
                required property var modelData
                readonly property var ws: modelData.ws
                readonly property string num: String(modelData.id).padStart(2, "0")
                width: stamp.implicitWidth
                height: 36
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ws ? ws.activate() : Spaces.go(modelData.id, win.modelData.name)
                BloodStamp {
                    id: stamp
                    anchors.centerIn: parent
                    label: spot.num
                    lit: spot.ws?.active ?? false
                    focused: spot.ws?.active ?? false
                    used: (spot.ws?.toplevels.values.length ?? 0) > 0
                    hovered: spot.containsMouse
                    urgent: spot.ws?.urgent ?? false
                }
            }
        }
    }
}
