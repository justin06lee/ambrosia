pragma Singleton
import QtQuick
import Ambrosia

// Calendar's sizes and colors. The sizes are macOS 27's, read from its
// window's frames and pictures (2026-12-10, in Dark); the Dark grounds,
// lines and inks are its too, as sRGB, read from a window that was not in
// front (a front window's inks are ours, a step brighter, and its today
// is red as the calendar list's is). An event's look was not seen (the
// Mac's were painted over before a look): bars, lines and blocks are ours
// in a Mac's manner. Light is ours throughout.
QtObject {
    readonly property bool dark: Theme.dark
    readonly property bool hiContrast: Theme.increaseContrast
    readonly property bool borders: Theme.increaseContrast || Theme.showBorders

    readonly property int windowRadius: 16
    readonly property int width: 935
    readonly property int height: 598
    readonly property int minWidth: 700
    readonly property int minHeight: 440

    // The bar: 52 tall. The lights' boxes are 16 from 18 across and down:
    // 14 across from 19. After them the calendar list's button, a circle
    // 38 from 7 down (a Mac's is a capsule of two with its Inbox, which
    // has nothing behind it here), then Add Event, 36 across. With the
    // list open its button ends 4 short of the list's edge and Add Event
    // starts 9 after it. In the middle the views: a capsule 242 by 38 of
    // four, the chosen on a pill inset 2. At the right Search, a circle
    // 38 ending 7 from the edge.
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property int controlY: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real listButtonX: 92
    readonly property int circle: 36
    readonly property int listCapsule: 78
    readonly property int circleY: 8
    readonly property int listButtonEnd: 4
    readonly property int addGap: 9
    readonly property int switcher: 240
    readonly property real segment: 60
    readonly property int searchEnd: 8
    readonly property int searchWidth: 210

    // Under the bar the title, about 32 from 15 across, 59 down (41
    // tall): what is bold and what is light. At the right, 67 down:
    // back, Today (68 wide) and on, capsules 27 tall and 2 apart, the
    // last ending 12 from the edge. The views start 101 down.
    readonly property int titleX: 15
    readonly property int titleY: 57
    readonly property int titleHeight: 41
    readonly property int titleSize: 32
    readonly property int navY: 68
    readonly property int nav: 25
    readonly property int navToday: 66
    readonly property int navGap: 4
    readonly property int navEnd: 13
    readonly property int viewTop: 101

    // By month: the weekdays' names on a row 34 tall, each ending 10.5
    // short of its column's right, its baseline 25 down; a rule under
    // them; six rows of days to the bottom. A day's number ends 13 short
    // of its cell's right, 9 down, 14; today's stands on a disc 24 whose
    // right is 4 short and top 4.5 down. Events from 33 down, each 16
    // tall, 17 apart.
    readonly property int monthHead: 34
    readonly property real monthNameEnd: 10.5
    readonly property int monthNameBase: 25
    readonly property int dayNumberEnd: 13
    readonly property int dayNumberTop: 9
    readonly property int dayNumberSize: 14
    readonly property int todayDisc: 25
    readonly property real todayDiscEnd: 4
    readonly property real todayDiscTop: 4.0
    readonly property int monthEventsTop: 33
    readonly property int monthEvent: 16
    readonly property int monthPitch: 17

    // By week and by day: the hours' gutter 60 wide; the days' names on
    // a row 41 tall with a rule under it; then the all-day row, 22 tall
    // with nothing in it (a bar 16, 18 apart), under a rule 3 thick; then
    // the hours, 35.75 apart. By day the column ends 58.5% across and a
    // panel takes the rest: a small month 7 in and 69 down the window
    // (columns 28, rows 18) and what is chosen.
    readonly property int gutter: 60
    readonly property real gutterEnd: 5.5
    readonly property int weekHead: 41
    readonly property int allDay: 22
    readonly property int allDayBar: 16
    readonly property int allDayPitch: 18
    readonly property int allDayRule: 3
    readonly property real hour: 35.1
    readonly property real dayColumn: 0.585
    readonly property int panelMonthX: 7
    readonly property int panelMonthY: 68
    readonly property int dayNameY: 109

    // By year: months four across, 227 apart from 27.5 across, 159.5 apart
    // from 120 down the window: the month's name in red, the weekdays'
    // letters 36 down, six rows 17.6 apart from 46 down; a month 199.5 wide.
    readonly property real yearX: 27.5
    readonly property real yearY: 18.5
    readonly property real yearMonth: 199.5
    readonly property real yearPitchX: 227
    readonly property real yearPitchY: 159.5

    // The calendar list: 220 wide; rows 32 from under the bar (a
    // section's name from 15; a calendar's box 16 from 17.5, its name
    // from 41); the chosen row a rounded fill inset 10. At the bottom,
    // under a rule, a small month 226 tall: its title 25 down, the
    // chevrons' cells 36 by 35 from 10 and 177.5 across and 18 down, the
    // days in cells 28 by 24 from 14 across and 79 down.
    readonly property int sidebarWidth: 220
    readonly property int listRow: 32
    readonly property int listHeadX: 15
    readonly property real listBoxX: 17.5
    readonly property int listBox: 16
    readonly property int listTextX: 41
    readonly property int sidebarInset: 10
    readonly property int miniHeight: 226

    // Dark & Light: true-sRGB matched to macOS 27.3 Golden Gate Calendar.
    readonly property color ground: dark ? Theme.tintGround("#2d2c2c", 0.015, true) : "#ffffff"
    readonly property color cell: dark ? Theme.tintGround("#242322", 0.02, true) : "#ffffff"
    readonly property color cellWeekend: dark ? Theme.tintGround("#2b2a2a", 0.02, true) : "#f9f9f9"
    readonly property color allDayCell: dark ? Theme.tintGround("#2d2c2c", 0.015, true) : "#ffffff"
    readonly property color allDayWeekend: dark ? Theme.tintGround("#2f2d2d", 0.015, true) : "#ffffff"
    // The day clicked on (where a paste goes): ours.
    readonly property color cellPicked: dark ? "#383533" : "#e9eef6"
    readonly property color line: hiContrast ? (dark ? "#787878" : "#9e9e9e") : (dark ? "#404040" : "#e6e6e6")
    readonly property color hourLine: hiContrast ? line : (dark ? "#404040" : "#19000000")
    readonly property color hourLineOff: hiContrast ? line : (dark ? "#333333" : "#08000000")
    readonly property color allDayRuleColor: hiContrast ? (dark ? "#828282" : "#8e8e8e") : (dark ? "#404040" : "#d8d8d8")
    readonly property color headRule: hiContrast ? (dark ? "#8a8a8a" : "#85848a") : (dark ? "#4c4c4c" : "#c7c6cc")
    readonly property color panel: dark ? Theme.tintGround("#2c2a29", 0.035, true) : "#efefee"
    readonly property color sidebarFill: dark ? Theme.tintGround("#272625", 0.02, true) : "#eeedec"
    readonly property color sidebarEdge: hiContrast ? (dark ? "#82807f" : "#8a8988") : (dark ? "#383635" : "#d8d7d6")
    readonly property color sidebarChosen: dark ? "#444241" : "#d8d7d6"
    readonly property color rim: hiContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color divider: hiContrast ? (dark ? "#787877" : "#9a9a9a") : (dark ? "#363635" : "#e5e5e5")

    readonly property color capsule: dark ? "#504f4d" : "#fdfdfd"
    readonly property color capsuleRim: borders ? (dark ? "#a09e9c" : "#66000000") : (dark ? "#6d6b69" : "#11000000")
    readonly property color capsuleDivider: hiContrast ? (dark ? "#a8a7a4" : "#8a8a8a") : (dark ? "#83827f" : "#cfcfcf")
    readonly property color pill: dark ? "#646362" : "#e8e8e8"
    readonly property color navFill: dark ? "#19ffffff" : "#10000000"
    readonly property color pressed: dark ? "#22ffffff" : "#14000000"
    readonly property color glyph: dark ? "#ffffff" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#7b7776" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#656463" : "#cdcdcd"
    readonly property color segmentInk: dark ? "#ffffff" : "#1d1d1d"
    readonly property color segmentInkInactive: dark ? "#7a7978" : "#b4b4b4"
    readonly property color segmentChosenInactive: dark ? "#8e8d8c" : "#9a9a9a"

    readonly property color title: dark ? "#ececec" : "#1d1d1d"
    readonly property color text: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color textInactive: dark ? "#9f9e9c" : "#757575"
    readonly property color weekend: dark ? "#a8a7a7" : "#8b8b8b"
    readonly property color otherMonth: dark ? "#646261" : "#c5c5c5"
    readonly property color second: dark ? "#a9a8a8" : "#8b8b8b"
    readonly property color hourDigit: dark ? "#bcbcbc" : "#646464"
    readonly property color hourHalf: dark ? "#636366" : "#aeaeb2"
    readonly property color faint: dark ? "#6a6664" : "#aaaaaa"
    readonly property color red: dark ? "#ff4245" : "#ff373c"
    readonly property color monthName: "#fd3d38"
    readonly property color todayOff: dark ? "#646261" : "#c4c4c4"
    // By year, a day with events is shaded by how many it has, as a
    // Mac shades a busy day (one, two, three or more): ours, unmeasured.
    readonly property var busy: dark ? ["#4a4020", "#6b4a1c", "#8a3a24"] : ["#fff1b8", "#ffd591", "#ffab8a"]
    readonly property color todayInk: dark ? "#000000" : "#ffffff"
    readonly property color selection: Theme.textHighlight
    readonly property color boxOff: dark ? "#414141" : "#c9c9c9"

    readonly property color cardFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color formRim: hiContrast ? (dark ? "#7e7e7e" : "#8e8e8e") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color field: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: hiContrast ? (dark ? "#7e7e7e" : "#8e8e8e") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color dim: dark ? "#20000000" : "#2d000000"

    // An event's colors, from its calendar's: a bar or a block is the
    // color thinned over what it lies on, its words the color made
    // lighter (Dark) or deeper (Light); chosen, it is the color itself
    // under white words.
    function eventFill(color, chosen) {
        return chosen ? color : Qt.alpha(color, dark ? 0.3 : 0.2);
    }
    function eventInk(color, chosen) {
        if (chosen)
            return "#ffffff";
        return dark ? Qt.tint(color, "#73ffffff") : Qt.darker(color, 1.9);
    }
}
