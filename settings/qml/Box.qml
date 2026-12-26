import QtQuick
import Ambrosia
import Settings

// A group of rows on a rounded fill, each parted from the next by a
// hairline 10 in from either side.
Rectangle {
    id: box

    default property alias rows: column.data
    // The rows on show (a Repeater among them takes no room).
    readonly property var shown: Array.prototype.filter.call(column.visibleChildren, item => item.height > 0)

    width: Look.boxWidth
    height: column.implicitHeight
    radius: Look.boxRadius
    color: Look.box
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: Theme.increaseContrast ? (Look.dark ? "#7a7876" : "#6e6e73") : Look.hairline

    Column {
        id: column
        width: parent.width
        spacing: 1
    }
    Repeater {
        model: Math.max(0, box.shown.length - 1)
        Rectangle {
            required property int index
            readonly property real lead: box.shown[index]?.dividerInset ?? Look.boxPadding
            readonly property real trail: box.shown[index]?.dividerEndInset ?? Look.boxPadding
            x: lead
            y: box.shown[index].y + box.shown[index].height
            width: box.width - lead - trail
            height: 1
            color: Theme.increaseContrast ? (Look.dark ? "#6b6967" : "#8e8e93") : Look.hairline
        }
    }
}
