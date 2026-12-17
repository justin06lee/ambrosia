import QtQuick
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// A month small: the weekdays' letters over six rows of days, this
// month's weekdays bold, its weekend days gray, the days of the months
// beside it dim, today on a disc; by year, a day with events shaded. In the calendar list, beside a day's
// hours, and twelve of them by year. A click picks a day.
Item {
    id: mini

    required property var window
    // A day in the month shown.
    property string month
    property real cellWidth: 28
    property real cellHeight: 24
    property real lettersHeight: 24
    property real daysGap: 0
    property real size: 12
    property real disc: 24
    // How many events each day has ({ day: count }), for shading; none:
    // no day is shaded.
    property var busy: null
    // Today's disc is red though the window isn't in front (the list's).
    property bool alwaysRed: false
    signal picked(string day)
    signal opened(string day)

    // Where a day of it stands (the first of its cells that says it).
    function cellRect(day) {
        const at = Math.max(0, [].concat.apply([], weeks).indexOf(day));
        return Qt.rect((at % 7) * cellWidth, lettersHeight + daysGap + Math.floor(at / 7) * cellHeight, cellWidth, cellHeight);
    }

    readonly property var weeks: Logic.monthWeeks(month, window.firstWeekday)
    readonly property string prefix: month.slice(0, 7)

    width: 7 * cellWidth
    height: lettersHeight + daysGap + 6 * cellHeight

    Repeater {
        model: 7
        Label {
            required property int index
            readonly property int weekday: (mini.window.firstWeekday + index) % 7
            x: index * mini.cellWidth
            width: mini.cellWidth
            height: mini.lettersHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: Logic.weekdays[weekday][0]
            font.pixelSize: Math.max(9, mini.size - 2)
            font.weight: 600
            color: Look.weekend
        }
    }
    Repeater {
        model: 42
        Item {
            id: cell
            required property int index
            readonly property string day: mini.weeks[Math.floor(index / 7)][index % 7]
            readonly property int weekday: (mini.window.firstWeekday + index) % 7
            readonly property bool here: day.startsWith(mini.prefix)
            readonly property bool today: day === mini.window.today
            x: (index % 7) * mini.cellWidth
            y: mini.lettersHeight + mini.daysGap + Math.floor(index / 7) * mini.cellHeight
            readonly property int count: mini.busy !== null && here ? mini.busy[day] ?? 0 : 0
            width: mini.cellWidth
            height: mini.cellHeight
            Rectangle {
                visible: cell.count > 0 && !cell.today
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3
                color: Look.busy[Math.min(3, cell.count) - 1]
            }
            Rectangle {
                visible: cell.today && cell.here
                anchors.centerIn: parent
                width: mini.disc
                height: width
                radius: width / 2
                color: mini.alwaysRed || mini.window.looksActive ? Look.red : Look.todayOff
            }
            Label {
                anchors.centerIn: parent
                text: Number(cell.day.slice(8))
                font.pixelSize: mini.size
                font.weight: cell.here && cell.weekday !== 0 && cell.weekday !== 6 ? 700 : cell.today && cell.here ? 700 : 400
                color: cell.today && cell.here ? Look.todayInk : !cell.here ? Look.otherMonth : cell.weekday === 0 || cell.weekday === 6 ? Look.weekend : Look.text
            }
            MouseArea {
                anchors.fill: parent
                onClicked: mini.picked(cell.day)
                onDoubleClicked: mini.opened(cell.day)
            }
        }
    }
}
