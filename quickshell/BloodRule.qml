import QtQuick

// A hairline divider with a small blood-red print mark, for the blood theme.
Item {
    id: root
    property color color: Theme.outline
    property color accent: Theme.primary
    implicitHeight: 12

    Rectangle {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: 1
        color: root.color
    }
    Rectangle {
        width: 14; height: 3
        radius: 0
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        color: root.accent
    }
    Rectangle {
        width: 3; height: 3
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        color: root.accent
        opacity: 0.7
    }
}
