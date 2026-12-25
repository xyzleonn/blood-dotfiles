import QtQuick
import QtQuick.Layouts
import "HeatmapDays.js" as HeatmapDays

// GitHub contributions of the last ten weeks, one column per week. Hover a day for its number,
// the arrows for older weeks show up with the mouse. Goes back as far as the data, a year.
Column {
    id: root
    // how many weeks back
    property int back: 0
    property var day: null
    readonly property var levels: ({ NONE: 0, FIRST_QUARTILE: 0.3, SECOND_QUARTILE: 0.5, THIRD_QUARTILE: 0.75, FOURTH_QUARTILE: 1 })
    readonly property var all: {
        const m = {};
        for (const w of GitHub.weeks) for (const d of w.contributionDays) m[d.date] = d;
        return m;
    }
    readonly property string oldest: GitHub.weeks[0]?.contributionDays[0].date ?? ""
    readonly property int weeks: 10
    readonly property var days: HeatmapDays.days(all, new Date(), weeks, back)
    readonly property var past: days.filter(d => !d.coming)
    readonly property int total: past.reduce((a, d) => a + Math.max(0, d.contributionCount), 0)
    readonly property real cell: width / weeks
    readonly property int row: 17
    // room for the month names
    readonly property int names: 16
    readonly property bool hovered: hover.hovered || area.containsMouse || older.hovered || newer.hovered || older.activeFocus || newer.activeFocus
    spacing: 8

    HoverHandler { id: hover }
    function text(date, format) { return Qt.locale("en_GB").toString(date, format); }
    function month(day, format) { return text(new Date(day + "T12:00:00"), format); }
    function go(n) { day = null; back += n; }

    component Arrow: Button {
        property bool shown
        flat: true
        size: 13
        implicitWidth: 26; implicitHeight: 28
        activeFocusOnTab: enabled
        opacity: enabled && shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
    }

    RowLayout {
        width: parent.width
        spacing: 0
        Column {
            Layout.fillWidth: true
            Label { width: parent.width; text: root.month(root.past[0].date, "MMM") + " – " + root.month(root.past[root.past.length - 1].date, "MMM yyyy"); size: 13; font.bold: true }
            Label {
                width: parent.width; size: 12; color: Theme.muted
                text: root.day ? `${root.day.contributionCount} on ${root.month(root.day.date, "ddd d MMM")}`
                    : GitHub.weeks.length ? root.total + " on GitHub" : "GitHub"
            }
        }
        Arrow { id: older; shown: root.hovered; icon: "󰅁"; enabled: root.oldest !== "" && root.oldest < root.days[0].date; onClicked: root.go(4) }
        Arrow { id: newer; shown: root.hovered; icon: "󰅂"; enabled: root.back > 0; onClicked: root.go(-4) }
    }
    Label {
        visible: GitHub.weeks.length === 0
        width: parent.width; size: 12; color: Theme.muted; wrapMode: Text.Wrap
        text: GitHub.failed ? "GitHub did not answer. Check \"gh auth status\"." : "Loading…"
    }
    Item {
        visible: GitHub.weeks.length > 0
        width: parent.width; height: root.names + root.row * 7
        Repeater {
            model: HeatmapDays.months(root.days)
            Label { required property var modelData; x: modelData.week * root.cell; text: root.month(modelData.date, "MMM"); size: 10; color: Theme.muted }
        }
        Repeater {
            model: root.days
            Rectangle {
                required property var modelData
                required property int index
                visible: !modelData.coming
                readonly property real level: root.levels[modelData.contributionLevel] ?? 0
                x: Math.floor(index / 7) * root.cell; y: root.names + (index % 7) * root.row
                width: root.cell - 3; height: root.row - 3; radius: Theme.round(3)
                color: level ? Theme.alpha(Theme.primary, level) : Theme.line
                // older than the data
                opacity: modelData.contributionCount < 0 ? 0.4 : 1
                border { width: root.day === modelData ? 1 : 0; color: Theme.text }
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: e => {
                const line = Math.floor((e.y - root.names) / root.row);
                const d = line < 0 || line > 6 ? null : root.days[Math.floor(e.x / root.cell) * 7 + line];
                root.day = d && !d.coming && d.contributionCount >= 0 ? d : null;
            }
            onExited: root.day = null
            onClicked: { UI.close(); UI.run(["xdg-open", "https://github.com/" + GitHub.login]); }
        }
    }
}
