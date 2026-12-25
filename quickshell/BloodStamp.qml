import QtQuick

// A workspace as a stamped Blood mark: solid blood-red stamp when active,
// hairline outline when occupied, quiet muted number when empty.
Item {
    id: root
    property string label: "01"
    property bool lit: false
    property bool focused: lit
    property bool used: false
    property bool urgent: false
    property bool hovered: false
    property bool compact: false

    implicitWidth: compact ? Math.max(24, textItem.implicitWidth + 10) : Math.max(48, textItem.implicitWidth + 24)
    implicitHeight: compact ? 22 : 34

    // Active / urgent stamp rectangle (tight 2px radius, subtle print tilt on desktop)
    Rectangle {
        anchors.fill: parent
        radius: 0
        rotation: root.compact || !root.lit ? 0 : (Number(root.label) % 2 === 0 ? 1.2 : -1.2)
        color: root.urgent ? Theme.error
            : root.lit ? (root.focused ? Theme.primary : Theme.alpha(Theme.primary, 0.72))
            : root.hovered ? Theme.high
            : root.used ? Theme.raised
            : "transparent"
        border {
            width: root.lit || root.urgent ? 0 : 1
            color: root.hovered ? Theme.primary
                : root.used ? Theme.alpha(Theme.secondary, 0.55)
                : Theme.outline
        }
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }

        Text {
            id: textItem
            anchors.centerIn: parent
            text: root.label
            color: root.lit || root.urgent ? Theme.ink
                : root.hovered ? Theme.text
                : root.used ? Theme.text
                : Theme.alpha(Theme.muted, 0.55)
            font {
                family: "OpenMono Condensed Medium"
                pixelSize: root.compact ? 12 : 14
                weight: Font.Medium
                letterSpacing: 1.0
            }
            Behavior on color { ColorAnimation { duration: 140 } }
        }
    }

    // Small underline tick for occupied inactive workspaces
    Rectangle {
        visible: !root.lit && !root.urgent && root.used && !root.compact
        width: 12; height: 2
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 3 }
        color: root.hovered ? Theme.primary : Theme.alpha(Theme.primary, 0.65)
    }
}
