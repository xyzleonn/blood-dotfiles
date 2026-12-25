import QtQuick
import QtQuick.Shapes

// Clear, thick glass: light runs along its rim, strongest at the upper left and lower right, and fades towards the middle.
// Lies on a Plate and follows its corners.
Item {
    id: root
    required property Rectangle plate
    anchors.fill: parent
    readonly property real light: Theme.dark ? 1 : 1.25

    component Rim: ShapePath {
        id: rim
        property real from: 0
        property real wide: 1
        property real bright: 1
        readonly property real to: from + wide
        function bend(r, by) { return Math.max(0, r - by); }
        function shine(a) { return Qt.rgba(1, 1, 1, Math.min(1, a * bright * root.light)); }
        strokeWidth: -1
        fillRule: ShapePath.OddEvenFill
        fillGradient: LinearGradient {
            x1: 0; y1: 0; x2: root.width; y2: root.height
            GradientStop { position: 0; color: rim.shine(0.85) }
            GradientStop { position: 0.3; color: rim.shine(0.3) }
            GradientStop { position: 0.6; color: rim.shine(0.16) }
            GradientStop { position: 1; color: rim.shine(0.6) }
        }
        PathRectangle {
            x: rim.from; y: rim.from; width: Math.max(0, root.width - 2 * rim.from); height: Math.max(0, root.height - 2 * rim.from)
            topLeftRadius: rim.bend(root.plate.topLeftRadius, rim.from); topRightRadius: rim.bend(root.plate.topRightRadius, rim.from)
            bottomLeftRadius: rim.bend(root.plate.bottomLeftRadius, rim.from); bottomRightRadius: rim.bend(root.plate.bottomRightRadius, rim.from)
        }
        PathRectangle {
            x: rim.to; y: rim.to; width: Math.max(0, root.width - 2 * rim.to); height: Math.max(0, root.height - 2 * rim.to)
            topLeftRadius: rim.bend(root.plate.topLeftRadius, rim.to); topRightRadius: rim.bend(root.plate.topRightRadius, rim.to)
            bottomLeftRadius: rim.bend(root.plate.bottomLeftRadius, rim.to); bottomRightRadius: rim.bend(root.plate.bottomRightRadius, rim.to)
        }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.plate.topLeftRadius; topRightRadius: root.plate.topRightRadius
        bottomLeftRadius: root.plate.bottomLeftRadius; bottomRightRadius: root.plate.bottomRightRadius
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.13 * root.light) }
            GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0.03 * root.light) }
            GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.07 * root.light) }
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Rim { wide: 1.4 }
        Rim { from: 1.4; wide: 2; bright: 0.3 }
        Rim { from: 3.4; wide: 2.6; bright: 0.14 }
    }
}
