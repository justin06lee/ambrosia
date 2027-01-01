import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// A year: its twelve months small, four across where there is room
// (Look.qml has the measures), each under its name in red. A click on a
// month's name shows the month; one on a day lists what the day holds
// (DayCard.qml), two show the day. A day with events is shaded, the more
// the deeper (unless the Settings say a year shows no events).
Flickable {
    id: year

    required property var window
    readonly property string number: window.day.slice(0, 4)
    readonly property int across: width >= 4 * 215 ? 4 : width >= 3 * 215 ? 3 : 2
    readonly property real pitch: Math.max(Look.yearMonth + 12, (width - Look.yearX) / across)
    // (Counted only while the year shows.)
    readonly property var busy: {
        window.revision;
        return visible && Prefs.yearEvents ? Logic.busyDays(window.calendars, number + "-01-01", number + "-12-31", window.hidden) : null;
    }

    contentHeight: Look.yearY + Math.ceil(12 / across) * Look.yearPitchY
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    Controls.ScrollBar.vertical: ScrollThumb {}

    Rectangle { width: year.width; height: Math.max(year.height, year.contentHeight); color: Look.cell }

    Repeater {
        model: 12
        Item {
            id: month
            required property int index
            readonly property string first: year.number + "-" + String(index + 1).padStart(2, "0") + "-01"
            anchors.left: parent.left
            anchors.leftMargin: Look.yearX + (index % year.across) * year.pitch
            y: Look.yearY + Math.floor(index / year.across) * Look.yearPitchY
            width: Look.yearMonth
            height: 150
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 9
                anchors.right: parent.right
                anchors.rightMargin: 9
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: Logic.localeMonth(month.index, false)
                font.pixelSize: 16
                weight: 400
                font.variableAxes: ({ "opsz": 16 })
                color: Look.monthName
                Accessible.role: Accessible.Button
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    onClicked: year.window.goTo(month.first, "month")
                }
            }
            MiniMonth {
                id: small
                y: 29.5
                window: year.window
                month: parent.first
                busy: year.busy
                cellWidth: Look.yearMonth / 7
                cellHeight: 14.3
                lettersHeight: 16
                daysGap: 7.5
                size: 8
                lettersSize: 8
                weekdayWeight: 600
                disc: 17.5
                onPicked: (day) => year.window.listDay(day, small, small.cellRect(day))
                onOpened: (day) => year.window.goTo(day, "day")
            }
        }
    }
}
