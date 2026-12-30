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
    property real lettersSize: Math.max(9, size - 2)
    property int weekdayWeight: 700
    property int weekendWeight: 400
    property real disc: 24
    // How many events each day has ({ day: count }), for shading; none:
    // no day is shaded.
    property var busy: null
    // Today's disc is red though the window isn't in front (the list's).
    property bool alwaysRed: false
    property bool showWeekNumbers: Prefs.weekNumbers
    signal picked(string day)
    signal opened(string day)

    readonly property real weekGutter: showWeekNumbers ? Math.max(18, Math.round(cellWidth * 0.72)) : 0

    // Where a day of it stands (the first of its cells that says it).
    function cellRect(day) {
        const at = Math.max(0, [].concat.apply([], weeks).indexOf(day));
        return Qt.rect(weekGutter + (at % 7) * cellWidth, lettersHeight + daysGap + Math.floor(at / 7) * cellHeight, cellWidth, cellHeight);
    }

    readonly property var weeks: Logic.monthWeeks(month, window.firstWeekday)
    readonly property string prefix: month.slice(0, 7)

    width: weekGutter + 7 * cellWidth
    height: lettersHeight + daysGap + 6 * cellHeight

    // Optional ISO / calendar week numbers along the left gutter.
    Repeater {
        model: mini.showWeekNumbers ? 6 : 0
        Label {
            required property int index
            x: 0
            y: mini.lettersHeight + mini.daysGap + index * mini.cellHeight
            width: mini.weekGutter - 3
            height: mini.cellHeight
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: Logic.weekNumber(mini.weeks[index][0], mini.window.firstWeekday)
            font.pixelSize: Math.max(8, mini.size - 3)
            font.weight: 500
            color: Look.otherMonth
        }
    }
    Rectangle {
        visible: mini.showWeekNumbers
        x: mini.weekGutter - 1
        y: mini.lettersHeight + mini.daysGap + 2
        width: 0.5
        height: 6 * mini.cellHeight - 4
        color: Look.line
    }

    Repeater {
        model: 7
        Label {
            required property int index
            readonly property int weekday: (mini.window.firstWeekday + index) % 7
            x: mini.weekGutter + index * mini.cellWidth
            width: mini.cellWidth
            height: mini.lettersHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: Logic.localeWeekday(weekday, "narrow")
            font.pixelSize: mini.lettersSize
            weight: 600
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
            x: mini.weekGutter + (index % 7) * mini.cellWidth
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
                weight: cell.today && cell.here ? 700 : !cell.here ? 400 : cell.weekday === 0 || cell.weekday === 6 ? mini.weekendWeight : mini.weekdayWeight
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
