import QtQuick

Rectangle {
    id: root
    property bool checked: false
    signal toggled(bool on)

    implicitWidth: 46
    implicitHeight: 26
    radius: Theme.blood ? 0 : Theme.round(13)
    activeFocusOnTab: true
    color: checked ? Theme.primary : Theme.blood ? Theme.raised : Theme.line
    border.width: activeFocus || Theme.pixel ? 2 : Theme.blood ? 1 : 0
    border.color: activeFocus || Theme.pixel ? Theme.text : checked ? Theme.primary : Theme.outline
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Keys.onSpacePressed: toggled(!checked)
    Keys.onReturnPressed: toggled(!checked)

    Gloss { sunken: true }
    Rectangle {
        width: 18; height: 18; radius: Theme.blood ? 0 : Theme.round(9)
        y: 4
        x: root.checked ? root.width - 22 : 4
        color: root.checked ? Theme.ink : Theme.muted
        Gloss {}
        Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggled(!root.checked) }
}
