import QtQuick

// What bar and dock lie on. fill: glass, liquid, solid, tint or none.
Rectangle {
    id: root
    property string fill: "glass"
    property int line: 0
    property int clear: -1 // how much shines through, percent. -1: like everything else, liquid glass is clearer
    readonly property real thick: clear >= 0 ? 1 - Math.min(100, clear) / 100 : fill === "liquid" ? 0.2 : Theme.glassAlpha
    property bool shown: true
    // the lantern and blood themes have no boxes on their own dark pictures, only a light shade on any other
    readonly property color glass: !(Theme.lantern || Theme.blood) ? Theme.glass : Wall.themed && !Wall.peeking ? "transparent" : Theme.alpha(Theme.surface, 0.6)
    readonly property color base: fill === "none" ? "transparent" : fill === "solid" ? Theme.alpha(Theme.surface, 1)
        : fill === "tint" ? Theme.alpha(Qt.tint(Theme.surface, Theme.alpha(Theme.primary, 0.28)), clear >= 0 ? thick : Math.max(0.6, thick))
        : fill === "liquid" || clear >= 0 ? Theme.alpha(Theme.surface, thick) : glass
    visible: shown
    color: Theme.pixel ? "transparent" : base
    border { width: Theme.pixel ? 0 : line; color: Theme.alpha(Theme.primary, 0.6) }
    Loader { anchors.fill: parent; active: Theme.pixel && root.fill !== "none"; sourceComponent: PixelBox { dot: 3; fill: Qt.rgba(root.base.r, root.base.g, root.base.b, 1) } }
    Gloss { shown: root.fill !== "none" && root.fill !== "liquid" }
    Loader { anchors.fill: parent; active: root.fill === "liquid" && !Theme.pixel; sourceComponent: LiquidGlass { plate: root } }
}
