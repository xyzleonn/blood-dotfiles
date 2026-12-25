import QtQuick

// Hairline print border with blood-red registration crop marks in the four corners.
Item {
    id: root
    property int size: 10
    property color frameColor: Theme.outline
    property color markColor: Theme.primary

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        radius: 0
        border { width: 1; color: root.frameColor }
    }
    Repeater {
        model: 4
        Item {
            required property int index
            readonly property bool atRight: index % 2 === 1
            readonly property bool atBottom: index > 1
            width: root.size; height: root.size
            x: atRight ? root.width - width : 0
            y: atBottom ? root.height - height : 0
            Rectangle {
                width: root.size; height: 2
                color: root.markColor
                y: parent.atBottom ? parent.height - height : 0
            }
            Rectangle {
                width: 2; height: root.size
                color: root.markColor
                x: parent.atRight ? parent.width - width : 0
            }
        }
    }
}
