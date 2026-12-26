import QtQuick

// Lightweight live animation overlay for the Blood wallpaper.
// Keeps the resolution-matched Blood PNG underneath and pauses automatically when windows cover the desktop or a game runs.
Item {
    id: root
    property bool active: true
    anchors.fill: parent

    readonly property bool wide: width > height
    readonly property real dropX: width * (wide ? 0.71 : 0.50)
    readonly property real dropY: height * (wide ? 0.50 : 0.62)
    property real phase: 0

    Timer {
        interval: 40 // ~25 fps, super light
        repeat: true
        running: root.active && Theme.blood && !Game.running
        onTriggered: {
            root.phase = (root.phase + 0.004) % 1.0;
        }
    }

    // 1) Breathing crimson halo pulse behind the Bayer-dithered drop
    Rectangle {
        readonly property real pulse: Math.sin(root.phase * Math.PI * 2) * 0.5 + 0.5
        readonly property real d: Math.min(root.width, root.height) * (0.48 + pulse * 0.08)
        x: root.dropX - d / 2
        y: root.dropY - d / 2
        width: d; height: d; radius: d / 2
        color: Qt.rgba(220 / 255, 31 / 255, 58 / 255, 0.035 + pulse * 0.04)
    }

    // 2) Slow vertical print-registration scanline sweep over the drop region
    Rectangle {
        x: root.wide ? root.width * 0.52 : 0
        width: root.wide ? root.width * 0.42 : root.width
        height: 2
        y: Math.round(root.height * root.phase)
        color: "#dc1f3a"
        opacity: 0.16 * Math.sin(root.phase * Math.PI)
    }

    // 3) Subtle vertical scan bar sweep along the drafting divider line (landscape)
    Rectangle {
        visible: root.wide
        x: Math.round(root.width * 0.71 - Math.min(root.width, root.height) * 0.255 - 24)
        width: 2
        height: 64
        y: Math.round(root.height * 0.10 + (root.height * 0.80 - 64) * (Math.sin(root.phase * Math.PI * 2) * 0.5 + 0.5))
        color: "#ff4057"
        opacity: 0.35
    }

    // 4) Breathing corner telemetry pip (top-right)
    Rectangle {
        anchors { right: parent.right; top: parent.top; rightMargin: Math.round(parent.width * 0.035); topMargin: Math.round(parent.height * 0.055) }
        width: 8; height: 8
        color: "#ff4057"
        opacity: 0.25 + 0.65 * (Math.sin(root.phase * Math.PI * 4) * 0.5 + 0.5)
    }
}
