import QtQuick

// The Blood drop mark from DESIGN.md (viewBox 0 0 1024 1024).
// Set `detailed: true` for the sculpted specular highlight + subtle rim shading.
// Set `framed: true` for tiny corner crop ticks around the bar launcher icon.
Canvas {
    id: root
    property color color: Theme.primary
    property real size: 18
    property bool detailed: false
    property bool framed: false
    readonly property string ink: color.toString()

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size
    onInkChanged: requestPaint()
    onDetailedChanged: requestPaint()
    onFramedChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        c.reset();

        // Optional minimal corner crop ticks for the top bar launcher
        if (framed) {
            const m = 0.5;
            const t = Math.max(3, Math.round(size * 0.19));
            c.strokeStyle = Qt.rgba(color.r, color.g, color.b, 0.55).toString();
            c.lineWidth = 1;
            c.beginPath();
            // top-left
            c.moveTo(m, m + t); c.lineTo(m, m); c.lineTo(m + t, m);
            // bottom-right
            c.moveTo(width - m, height - m - t); c.lineTo(width - m, height - m); c.lineTo(width - m - t, height - m);
            c.stroke();
        }

        const inner = framed ? 0.78 : 1.0;
        const s = Math.min((width * inner) / 340, (height * inner) / 430);
        c.save();
        c.translate(width / 2 - 512 * s, height / 2 - 510 * s);
        c.scale(s, s);

        function dropPath() {
            c.beginPath();
            c.moveTo(494.75, 307.37);
            c.bezierCurveTo(502, 294, 522, 294, 529.25, 307.37);
            c.lineTo(648.24, 509.99);
            c.bezierCurveTo(705, 608, 635, 725, 512, 725);
            c.bezierCurveTo(389, 725, 319, 608, 375.76, 509.99);
            c.closePath();
        }

        // Base fill (subtle directional gradient when detailed)
        dropPath();
        if (detailed) {
            const g = c.createLinearGradient(390, 340, 640, 710);
            g.addColorStop(0, Qt.lighter(color, 1.18).toString());
            g.addColorStop(0.5, ink);
            g.addColorStop(1, Qt.darker(color, 1.55).toString());
            c.fillStyle = g;
        } else {
            c.fillStyle = ink;
        }
        c.fill();

        if (detailed) {
            // Subtle crisp inner highlight crescent on the left curve
            c.save();
            dropPath();
            c.clip();

            c.strokeStyle = Qt.rgba(1, 0.86, 0.88, 0.62).toString();
            c.lineWidth = 22;
            c.lineCap = "round";
            c.beginPath();
            c.moveTo(458, 452);
            c.bezierCurveTo(426, 515, 412, 578, 434, 628);
            c.stroke();

            // Tiny bright specular pip
            c.fillStyle = Qt.rgba(1, 0.94, 0.95, 0.82).toString();
            c.beginPath();
            c.arc(466, 418, 12, 0, Math.PI * 2);
            c.fill();

            // Subtle dark rim on bottom-right for ink depth
            c.strokeStyle = Qt.rgba(0.04, 0.01, 0.02, 0.45).toString();
            c.lineWidth = 24;
            c.beginPath();
            c.moveTo(618, 560);
            c.bezierCurveTo(628, 635, 580, 695, 510, 702);
            c.stroke();

            c.restore();

            // Crisp hairline outline so the silhouette pops against #0a0a0a
            dropPath();
            c.strokeStyle = Qt.rgba(0.95, 0.22, 0.34, 0.45).toString();
            c.lineWidth = 10;
            c.stroke();
        }

        c.restore();
    }
}
