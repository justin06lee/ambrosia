import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// A week, or one day (Look.qml has the measures): the days' names, the
// all-day row with what lasts whole days as bars, and under a thick rule
// the hours, which scroll: an event with times is a block down its day,
// those at the same time side by side. A click chooses one, two open its
// card; a block is dragged to another time or day, and its foot to make
// it longer. Two clicks on an hour make an event there. Today has a red
// line at now. By day a panel takes the right side: a small month, and
// what is chosen. A reminder stands at its time (or, with a day alone,
// among what lasts the day) as a line with its circle, which a click
// ticks; two clicks open Reminders; it isn't dragged. With the Settings'
// week numbers, a week's stands over the hours' gutter.
Item {
    id: week

    required property var window
    property var days: []
    readonly property bool front: window.looksActive
    readonly property bool single: days.length === 1
    readonly property real columnsRight: single ? Math.round(width * Look.dayColumn) : width
    readonly property real dayOffset: (single && Theme.isRtl) ? (width - columnsRight) : 0
    readonly property real gridRight: columnsRight - (scrollTrack.visible && scrollTrack.alwaysVisible ? (11 + scrollTrack.rightPad + 1) : 0)
    readonly property real columnWidth: Math.max(1, (columnsRight - Look.gutter) / Math.max(1, days.length))
    readonly property var allDays: visible ? Logic.weekLayout(days, window.events.filter(each => each.allDay), 1000).items : []
    readonly property real allDayHeight: Math.max(Look.allDay, allDays.reduce((most, item) => Math.max(most, item.slot + 1), 0) * Look.allDayPitch + 4)
    readonly property real hoursTop: Look.weekHead + 1 + allDayHeight + Look.allDayRule
    readonly property real hourHeight: (Prefs.hoursShown === 12 || flick.height < 100) ? Look.hour : Math.max(20, flick.height / Math.max(6, Math.min(24, Prefs.hoursShown)))
    // Every day's blocks, each with its column.
    readonly property var blocks: {
        const out = [];
        if (!visible)
            return out;
        days.forEach((day, column) => {
            for (const block of Logic.dayBlocks(day, window.events))
                out.push(Object.assign({ column: column }, block));
        });
        return out;
    }
    readonly property int todayColumn: days.indexOf(window.today)
    readonly property real nowMinutes: {
        const at = new Date(window.now);
        return at.getHours() * 60 + at.getMinutes();
    }
    // The block (or bar) being dragged, by how many days and minutes;
    // `stretching`: its foot, not itself.
    property string dragging: ""
    property bool stretching: false
    property int dragDays: 0
    property int dragMinutes: 0

    function columnX(column) {
        return Look.gutter + Math.round(column * columnWidth);
    }
    function blockRect(block) {
        const x = columnX(block.column), wide = Math.max(1, columnX(block.column + 1) - x - 3);
        const lanes = Math.max(1, block.lanes || 1);
        const tall = Math.max(block.to, block.from + 15) - block.from;
        return Qt.rect(x + 1 + block.lane * wide / lanes, block.from / 60 * hourHeight + 1, Math.max(1, wide / lanes - 1), Math.max(14, tall / 60 * hourHeight - 2));
    }
    function barRect(item) {
        const x = columnX(item.column);
        return Qt.rect(x + 1, Look.weekHead + 3 + item.slot * Look.allDayPitch, columnX(item.column + item.span) - x - 3, Look.allDayBar);
    }
    // Where an event stands (its first piece), or null.
    function rectOf(key) {
        const block = blocks.find(each => each.shown.key === key);
        if (block !== undefined) {
            const at = blockRect(block);
            const top = Math.max(hoursTop, Math.min(height - 20, flick.y + at.y - flick.contentY));
            return Qt.rect(dayOffset + at.x, top, at.width, Math.min(at.height, 60));
        }
        const bar = allDays.find(each => each.shown.key === key);
        if (bar === undefined)
            return null;
        const b = barRect(bar);
        return Qt.rect(dayOffset + b.x, b.y, b.width, b.height);
    }
    // The hours first shown: from the hour days start at, later when now
    // would be out of sight.
    property bool scrolled: false
    function settle() {
        if (scrolled || !visible || flick.height < 100 || hourHeight <= 0)
            return;
        scrolled = true;
        const room = flick.height / Math.max(1, hourHeight);
        let top = Prefs.dayStart;
        if (todayColumn >= 0 && nowMinutes / 60 > top + room - 1.5)
            top = nowMinutes / 60 + 1.5 - room;
        flick.contentY = Math.max(0, Math.min(24 - room, top)) * hourHeight;
    }
    Connections {
        target: Prefs
        function onDayStartChanged() { week.scrolled = false; Qt.callLater(week.settle); }
        function onHoursShownChanged() { week.scrolled = false; Qt.callLater(week.settle); }
    }
    onVisibleChanged: {
        scrolled = false;
        Qt.callLater(settle);
    }
    onHeightChanged: Qt.callLater(settle)

    // By day: the panel at the trailing edge (right in LTR, left in RTL), running flush from top to bottom of the window.
    Rectangle {
        visible: week.single
        anchors.right: parent.right
        y: -Look.viewTop
        width: parent.width - week.columnsRight
        height: parent.height - y
        color: Look.panel

        MiniMonth {
            anchors.left: parent.left
            anchors.leftMargin: Look.panelMonthX
            y: Look.panelMonthY
            window: week.window
            month: week.window.day
            cellHeight: 18
            lettersHeight: 17
            daysGap: 2.0
            size: 11
            lettersSize: 11
            weekendWeight: 700
            disc: 20
            onPicked: (day) => week.window.goTo(day)
        }
        Label {
            visible: week.window.chosenEvent === null
            anchors.horizontalCenter: parent.horizontalCenter
            y: 286
            text: qsTr("No Event Selected")
            font.pixelSize: 20
            font.variableAxes: ({ "opsz": 20 })
            color: Look.faint
        }
        // What is chosen, in words.
        Column {
            id: about
            readonly property var shown: week.window.chosenEvent
            readonly property var at: {
                week.window.revision;
                return shown === null ? null : week.window.find(shown.key);
            }
            visible: shown !== null
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 218
            spacing: 4
            Row {
                spacing: 8
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 3
                    color: about.shown?.color ?? "transparent"
                }
                Label {
                    width: about.width - 18
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    text: about.shown?.title ?? ""
                    textFormat: Text.PlainText
                    font.pixelSize: 17
                    font.weight: 600
                    color: Look.text
                }
            }
            Label {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                text: about.at?.event.location ?? ""
                textFormat: Text.PlainText
                color: Look.second
            }
            Item { width: 1; height: 4 }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: about.shown === null ? "" : Logic.whenText(about.shown, App.hour24)
                color: Look.text
            }
            Label {
                visible: about.shown?.repeats ?? false
                text: qsTr("Repeats")
                color: Look.second
            }
            Label {
                visible: !!about.shown?.reminder
                width: parent.width
                elide: Text.ElideRight
                text: about.shown?.reminder ? qsTr("Reminders: %1").arg(about.shown.list) : ""
                textFormat: Text.PlainText
                color: Look.second
            }
            Label {
                readonly property string urlText: (about.at?.event.url ?? "").trim()
                visible: urlText !== ""
                width: parent.width
                elide: Text.ElideRight
                text: urlText
                textFormat: Text.PlainText
                color: Theme.accent.bg
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: App.openUrl(parent.urlText)
                }
            }
            Item { width: 1; height: 4 }
            Label {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 8
                elide: Text.ElideRight
                text: about.at?.event.notes ?? ""
                textFormat: Text.PlainText
                color: Look.second
            }
        }
    }

    // By day: the weekday. By week: each day's name and number over its
    // column, today's number on a disc.
    Item {
        id: scheduleArea
        x: week.dayOffset
        y: 0
        width: week.columnsRight
        height: week.height

    Item {
        visible: week.single
        x: 0
        y: 0
        width: week.columnsRight
        height: Look.weekHead
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 15
            y: Look.dayNameY - Look.viewTop
            text: week.single && week.days.length > 0 ? Logic.localeWeekday(Logic.weekdayOf(week.days[0]), "long") : ""
            font.pixelSize: 20
            font.variableAxes: ({ "opsz": 20 })
            color: Look.title
        }
    }
    Repeater {
        model: week.single ? [] : week.days
        Item {
            id: head
            required property string modelData
            required property int index
            readonly property int weekday: Logic.weekdayOf(modelData)
            readonly property bool today: modelData === week.window.today
            x: week.columnX(index)
            width: week.columnX(index + 1) - x
            height: Look.weekHead
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: head.today ? 3.0 : 1
                y: 13.5
                height: 26
                spacing: 5
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Logic.localeWeekday(head.weekday, "short")
                    font.pixelSize: 16
                    font.variableAxes: ({ "opsz": 16 })
                    color: head.weekday === 0 || head.weekday === 6 ? Look.weekend : Look.text
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: head.today ? 26 : number.width
                    height: 26
                    radius: 13
                    color: !head.today ? "transparent" : week.front ? Look.red : Look.todayOff
                    Label {
                        id: number
                        anchors.centerIn: parent
                        text: Number(head.modelData.slice(8))
                        font.pixelSize: 16
                        weight: head.today ? (Look.dark ? 500 : 600) : 400
                        font.variableAxes: head.today ? Theme.axesFor(16, undefined, Look.dark ? 500 : 600) : ({ "opsz": 16 })
                        color: head.today ? Look.todayInk : head.weekday === 0 || head.weekday === 6 ? Look.weekend : Look.text
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: week.window.pick(head.modelData)
                onDoubleClicked: {
                    week.window.day = head.modelData;
                    week.window.view = "day";
                }
            }
        }
    }
    // The week's number, over the gutter.
    Label {
        visible: Prefs.weekNumbers && !week.single && week.days.length > 0
        x: Look.gutter - Look.gutterEnd - width
        y: 12 + (24 - height) / 2
        text: visible ? "W" + Logic.weekNumber(week.days[0], week.window.firstWeekday) : ""
        font.pixelSize: 11
        font.weight: 600
        color: Look.second
    }
    Rectangle { y: Look.weekHead; width: week.columnsRight; height: 1; color: Look.line }

    // The all-day row.
    Repeater {
        model: week.days
        Rectangle {
            required property string modelData
            required property int index
            readonly property int weekday: Logic.weekdayOf(modelData)
            x: week.columnX(index)
            y: Look.weekHead + 1
            width: week.columnX(index + 1) - x
            height: week.allDayHeight
            color: week.days.length > 1 && modelData === week.window.picked ? Look.cellPicked : weekday === 0 || weekday === 6 ? Look.allDayWeekend : Look.allDayCell
            Rectangle { visible: parent.index > 0; width: 1; height: parent.height; color: Look.line }
        }
    }
    Label {
        x: Look.gutter - 3.5 - width
        y: Look.weekHead + 1 + (Look.allDay - height) / 2
        text: qsTr("all-day")
        font.pixelSize: 11
        weight: 500
        color: Look.second
    }
    MouseArea {
        x: Look.gutter
        y: Look.weekHead + 1
        width: week.columnsRight - x
        height: week.allDayHeight
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: (mouse) => {
            if (mouse.button === Qt.RightButton && week.days.length > 0)
                week.window.openDayMenu(week.days[Math.max(0, Math.min(week.days.length - 1, Math.floor(mouse.x / week.columnWidth)))], "");
        }
        onClicked: (mouse) => {
            if (mouse.button !== Qt.LeftButton || week.days.length === 0) return;
            week.window.pick(week.days[Math.max(0, Math.min(week.days.length - 1, Math.floor(mouse.x / week.columnWidth)))]);
        }
        onDoubleClicked: (mouse) => {
            if (mouse.button !== Qt.LeftButton || week.days.length === 0) return;
            week.window.newEvent(week.days[Math.max(0, Math.min(week.days.length - 1, Math.floor(mouse.x / week.columnWidth)))], "");
        }
    }
    Repeater {
        model: week.allDays
        Rectangle {
            id: bar
            required property var modelData
            readonly property var shown: modelData.shown
            readonly property bool chosen: week.window.chosen === shown.key
            readonly property rect at: week.barRect(modelData)
            readonly property bool moving: week.dragging === shown.key
            readonly property bool reminder: !!shown.reminder
            x: at.x + (moving ? week.dragDays * week.columnWidth : 0)
            y: at.y
            width: at.width
            height: at.height
            topLeftRadius: modelData.head ? 4 : 0
            bottomLeftRadius: topLeftRadius
            topRightRadius: modelData.tail ? 4 : 0
            bottomRightRadius: topRightRadius
            // (A reminder is a line: a ground only while chosen.)
            color: reminder && !chosen ? "transparent" : Look.eventFill(shown.color, chosen)
            opacity: moving ? 0.7 : 1
            Accessible.role: Accessible.ListItem
            Accessible.name: shown.title
            Label {
                anchors.left: parent.left
                anchors.leftMargin: bar.reminder ? 19 : 6
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: bar.shown.title
                font.pixelSize: 12
                font.weight: bar.reminder ? 500 : 600
                color: !bar.reminder ? Look.eventInk(bar.shown.color, bar.chosen) : bar.chosen ? "#ffffff" : bar.shown.done ? Look.second : Look.text
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property real from: 0
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        week.window.openEventMenu(bar.shown.key);
                        return;
                    }
                    from = mapToItem(week, mouse.x, mouse.y).x;
                    week.window.dragAborted = false;
                    week.window.dragCopyMode = false;
                    week.window.choose(bar.shown.key);
                    week.window.takeKeys();
                }
                onPositionChanged: (mouse) => {
                    if (!pressed || !(mouse.buttons & Qt.LeftButton) || week.window.dragAborted)
                        return;
                    if (!week.window.canDragEvent(bar.shown.key))
                        return;
                    const by = mapToItem(week, mouse.x, mouse.y).x - from;
                    if (week.dragging === "" && Math.abs(by) > 6) {
                        week.stretching = false;
                        week.dragMinutes = 0;
                        week.dragging = bar.shown.key;
                        if (!bar.reminder)
                            week.window.dragEventKey = bar.shown.key;
                    }
                    if (week.dragging !== "") {
                        week.dragDays = week.single ? 0 : Math.round(by / week.columnWidth);
                        week.window.dragCopyMode = !bar.reminder && !!(mouse.modifiers & Qt.AltModifier);
                        if (!bar.reminder)
                            week.window.updateSidebarDrop(this, mouse.x, mouse.y);
                    }
                }
                onReleased: (mouse) => {
                    const aborted = week.window.dragAborted;
                    const key = week.dragging, by = week.dragDays;
                    const copy = !bar.reminder && !!(mouse.modifiers & Qt.AltModifier);
                    week.dragging = "";
                    week.dragDays = 0;
                    week.window.dragAborted = false;
                    if (aborted) {
                        week.window.cancelSidebarDrop();
                        return;
                    }
                    if (key !== "" && !bar.reminder && week.window.finishSidebarDrop(key, copy))
                        return;
                    week.window.cancelSidebarDrop();
                    if (key !== "" && by !== 0) {
                        if (copy)
                            Qt.callLater(week.window.duplicateBy, key, by, 0);
                        else
                            Qt.callLater(week.window.moveBy, key, by, 0);
                    }
                }
                onCanceled: {
                    week.dragging = "";
                    week.dragDays = 0;
                    week.dragMinutes = 0;
                    week.stretching = false;
                    week.window.cancelSidebarDrop();
                }
                onDoubleClicked: week.window.openCard(bar.shown.key, false)
            }
            Tick {
                visible: bar.reminder
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                tint: bar.shown.color
                done: !!bar.shown.done
                chosen: bar.chosen
                onToggled: week.window.tickReminder(bar.shown.key)
            }
        }
    }
    Rectangle { y: Look.weekHead + 1 + week.allDayHeight; width: week.columnsRight; height: Look.allDayRule; color: Look.allDayRuleColor }

    // The hours.
    Flickable {
        id: flick
        y: week.hoursTop
        width: week.columnsRight
        height: parent.height - y
        contentHeight: 24 * week.hourHeight + 17
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Repeater {
            model: week.days
            Rectangle {
                required property string modelData
                required property int index
                readonly property int weekday: Logic.weekdayOf(modelData)
                x: week.columnX(index)
                width: week.columnX(index + 1) - x
                height: flick.contentHeight
                color: week.days.length > 1 && modelData === week.window.picked ? Look.cellPicked : weekday === 0 || weekday === 6 ? Look.cellWeekend : Look.cell
                // Subtle off-hours shading before Prefs.dayStart and after Prefs.dayEnd when customized.
                Rectangle {
                    visible: Prefs.dayStart > 0 && Prefs.dayStart < 24 && (Prefs.dayStart !== 8 || Prefs.dayEnd !== 18)
                    x: 0; y: 0; width: parent.width; height: Prefs.dayStart * week.hourHeight
                    color: Qt.alpha("#000000", Look.dark ? 0.14 : 0.035)
                }
                Rectangle {
                    visible: Prefs.dayEnd > Prefs.dayStart && Prefs.dayEnd < 24 && (Prefs.dayStart !== 8 || Prefs.dayEnd !== 18)
                    x: 0; y: Prefs.dayEnd * week.hourHeight; width: parent.width; height: Math.max(0, parent.height - y)
                    color: Qt.alpha("#000000", Look.dark ? 0.14 : 0.035)
                }
                Rectangle { visible: parent.index > 0; width: 1; height: parent.height; color: Look.line }
            }
        }
        Repeater {
            model: 24
            Item {
                id: mark
                required property int index
                readonly property var said: index === 23 ? ({ text: App.hour24 ? "24:00" : "12", half: App.hour24 ? "" : qsTr("AM") }) : Logic.hourLabel(index + 1, App.hour24)
                y: Math.round((index + 1) * week.hourHeight * 2) / 2
                width: flick.width
                Rectangle {
                    x: Look.gutter
                    width: Math.max(0, week.gridRight - x)
                    height: 1
                    color: (mark.index + 1) >= Prefs.dayStart && (mark.index + 1) <= Prefs.dayEnd ? Look.hourLine : Look.hourLineOff
                }
                Row {
                    // Hide only labels behind the red now-time badge; let Flickable clip top/bottom naturally.
                    visible: (week.todayColumn < 0 || Math.abs((mark.index + 1) * 60 - week.nowMinutes) > 18)
                    x: Look.gutter - Look.gutterEnd - width
                    y: -height / 2 + 1
                    spacing: 3
                    Label {
                        id: hourText
                        text: mark.said.text
                        font.pixelSize: mark.said.half !== "" ? 14 : 11
                        weight: mark.said.half !== "" ? 400 : 500
                        color: week.front ? Look.hourDigit : Look.textInactive
                    }
                    Label {
                        visible: text !== ""
                        anchors.baseline: hourText.baseline
                        text: mark.said.half
                        font.pixelSize: 9
                        weight: 500
                        color: Look.hourHalf
                    }
                }
            }
        }

        // A click on an hour: nothing is chosen; two make an event there,
        // and a drag down the hours makes one as long.
        MouseArea {
            id: ground
            // The column, and the minutes the drag runs from and to.
            property int column: 0
            property int from: 0
            property int to: 0
            property bool drawing: false
            function minutesAt(y, step) {
                return Math.max(0, Math.min(1440, Math.round(y / Math.max(1, week.hourHeight) * 60 / step) * step));
            }
            function time(minutes) {
                const at = Math.min(1425, minutes);
                return String(Math.floor(at / 60)).padStart(2, "0") + ":" + String(at % 60).padStart(2, "0");
            }
            x: Look.gutter
            width: flick.width - x
            height: flick.contentHeight
            preventStealing: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                if (week.days.length === 0)
                    return;
                column = Math.max(0, Math.min(week.days.length - 1, Math.floor(mouse.x / week.columnWidth)));
                if (mouse.button === Qt.RightButton) {
                    drawing = false;
                    const at = Math.max(0, Math.min(47, Math.floor(mouse.y / Math.max(1, week.hourHeight) * 2))) * 30;
                    week.window.openDayMenu(week.days[column], time(at));
                    return;
                }
                from = minutesAt(mouse.y, 15);
                to = from;
                drawing = false;
            }
            onPositionChanged: (mouse) => {
                if (!pressed || !(mouse.buttons & Qt.LeftButton))
                    return;
                to = minutesAt(mouse.y, 15);
                if (Math.abs(to - from) >= 15)
                    drawing = true;
            }
            onReleased: {
                if (!drawing)
                    return;
                drawing = false;
                const first = Math.min(from, to), length = Math.abs(to - from);
                if (length >= 15 && column >= 0 && column < week.days.length)
                    week.window.newEvent(week.days[column], time(first), length);
            }
            onCanceled: drawing = false
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton && column >= 0 && column < week.days.length)
                    week.window.pick(week.days[column]);
            }
            onDoubleClicked: (mouse) => {
                if (mouse.button !== Qt.LeftButton || column < 0 || column >= week.days.length)
                    return;
                const at = Math.max(0, Math.min(47, Math.floor(mouse.y / Math.max(1, week.hourHeight) * 2))) * 30;
                week.window.newEvent(week.days[column], time(at));
            }
        }
        Rectangle {
            visible: ground.drawing
            x: week.columnX(ground.column) + 1
            y: Math.min(ground.from, ground.to) / 60 * week.hourHeight + 1
            z: 2
            width: week.columnX(ground.column + 1) - week.columnX(ground.column) - 3
            height: Math.max(8, Math.abs(ground.to - ground.from) / 60 * week.hourHeight - 2)
            radius: 4
            color: Qt.alpha(Theme.accent.bg, 0.45)
            border.width: 1
            border.color: Theme.accent.bg
        }

        // Shaded travel-time strips directly above timed events with Travel Time set.
        Repeater {
            model: week.blocks.filter(b => !b.shown.reminder && (b.shown.travelMinutes ?? 0) > 0 && b.shown.start.date === week.days[b.column])
            Rectangle {
                required property var modelData
                readonly property rect at: week.blockRect(modelData)
                readonly property real travelH: Math.max(12, modelData.shown.travelMinutes / 60 * week.hourHeight)
                x: at.x
                y: Math.max(0, at.y - travelH)
                width: at.width
                height: Math.min(travelH, at.y)
                topLeftRadius: 4
                topRightRadius: 4
                color: Qt.alpha(modelData.shown.color, Look.dark ? 0.16 : 0.12)
                border.width: 0.5
                border.color: Qt.alpha(modelData.shown.color, 0.45)
                clip: true
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    y: 1
                    elide: Text.ElideRight
                    text: Logic.travelLabel(parent.modelData.shown.travelMinutes)
                    font.pixelSize: 10
                    font.italic: true
                    color: Look.eventInk(parent.modelData.shown.color, false)
                    opacity: 0.85
                }
            }
        }

        Repeater {
            model: week.blocks
            Rectangle {
                id: block
                required property var modelData
                readonly property var shown: modelData.shown
                readonly property bool chosen: week.window.chosen === shown.key
                readonly property rect at: week.blockRect(modelData)
                readonly property bool moving: week.dragging === shown.key && !week.stretching
                readonly property bool growing: week.dragging === shown.key && week.stretching
                // Its foot is the event's end (not a midnight it goes on past).
                readonly property bool ends: shown.last === week.days[modelData.column]
                readonly property bool reminder: !!shown.reminder
                x: at.x + (moving ? week.dragDays * week.columnWidth : 0)
                y: at.y + (moving ? week.dragMinutes / 60 * week.hourHeight : 0)
                z: moving || growing ? 2 : chosen ? 1 : 0
                width: at.width
                height: reminder ? 17 : Math.max(12, at.height + (growing ? week.dragMinutes / 60 * week.hourHeight : 0))
                radius: 4
                color: Look.eventFill(shown.color, chosen)
                opacity: moving ? 0.8 : 1
                clip: true
                Accessible.role: Accessible.ListItem
                Accessible.name: shown.title

                // (Over the ground, so what is behind doesn't show through
                // where blocks meet a line.)
                Rectangle { anchors.fill: parent; z: -1; radius: 4; color: Look.cell; visible: !block.chosen }
                Rectangle { anchors.left: parent.left; width: 3; height: parent.height; color: block.shown.color; visible: !block.chosen && !block.reminder }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: block.reminder ? 19 : 7
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: block.reminder ? 1 : 2
                    Label {
                        width: parent.width
                        elide: Text.ElideRight
                        text: block.shown.title
                        textFormat: Text.PlainText
                        font.pixelSize: 12
                        font.weight: 600
                        color: Look.eventInk(block.shown.color, block.chosen)
                        opacity: block.shown.done ? 0.6 : 1
                    }
                    Label {
                        visible: block.height > 30
                        width: parent.width
                        elide: Text.ElideRight
                        text: Logic.shortTime(block.shown.start.time, App.hour24) + (block.shown.location !== "" ? ", " + block.shown.location : "")
                        font.pixelSize: 11
                        color: Look.eventInk(block.shown.color, block.chosen)
                        opacity: 0.85
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    property real fromX: 0
                    property real fromY: 0
                    property bool foot: false
                    preventStealing: true
                    cursorShape: block.ends && !block.reminder && mouseY > height - 6 ? Qt.SizeVerCursor : Qt.ArrowCursor
                    hoverEnabled: true
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            week.window.openEventMenu(block.shown.key);
                            return;
                        }
                        const point = mapToItem(week, mouse.x, mouse.y);
                        fromX = point.x;
                        fromY = point.y + flick.contentY;
                        foot = block.ends && !block.reminder && mouse.y > height - 6;
                        week.window.dragAborted = false;
                        week.window.dragCopyMode = false;
                        week.window.choose(block.shown.key);
                        week.window.takeKeys();
                    }
                    onPositionChanged: (mouse) => {
                        if (!pressed || !(mouse.buttons & Qt.LeftButton) || week.window.dragAborted)
                            return;
                        if (!week.window.canDragEvent(block.shown.key))
                            return;
                        const point = mapToItem(week, mouse.x, mouse.y);
                        const byX = point.x - fromX, byY = point.y + flick.contentY - fromY;
                        if (week.dragging === "" && Math.abs(byX) + Math.abs(byY) > 6) {
                            week.stretching = foot;
                            week.dragging = block.shown.key;
                            if (!foot && !block.reminder)
                                week.window.dragEventKey = block.shown.key;
                        }
                        if (week.dragging === "")
                            return;
                        week.dragMinutes = Math.round(byY / Math.max(1, week.hourHeight) * 4) * 15;
                        week.dragDays = foot || week.single ? 0 : Math.round(byX / week.columnWidth);
                        week.window.dragCopyMode = !foot && !block.reminder && !!(mouse.modifiers & Qt.AltModifier);
                        if (!foot && !block.reminder)
                            week.window.updateSidebarDrop(this, mouse.x, mouse.y);
                    }
                    onReleased: (mouse) => {
                        const aborted = week.window.dragAborted;
                        const key = week.dragging, days = week.dragDays, minutes = week.dragMinutes, foot = week.stretching;
                        const copy = !foot && !block.reminder && !!(mouse.modifiers & Qt.AltModifier);
                        week.dragging = "";
                        week.dragDays = 0;
                        week.dragMinutes = 0;
                        week.stretching = false;
                        week.window.dragAborted = false;
                        if (aborted || key === "") {
                            week.window.cancelSidebarDrop();
                            return;
                        }
                        if (!foot && !block.reminder && week.window.finishSidebarDrop(key, copy))
                            return;
                        week.window.cancelSidebarDrop();
                        if (foot)
                            Qt.callLater(week.window.resizeBy, key, minutes);
                        else if (copy)
                            Qt.callLater(week.window.duplicateBy, key, days, minutes);
                        else
                            Qt.callLater(week.window.moveBy, key, days, minutes);
                    }
                    onCanceled: {
                        week.dragging = "";
                        week.window.cancelSidebarDrop();
                    }
                    onDoubleClicked: week.window.openCard(block.shown.key, false)
                }
                Tick {
                    visible: block.reminder
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    y: 2.5
                    tint: block.shown.color
                    done: !!block.shown.done
                    chosen: block.chosen
                    onToggled: week.window.tickReminder(block.shown.key)
                }
            }
        }

        // Now: a red line across today, its time in a red capsule pill in the gutter.
        Item {
            visible: week.todayColumn >= 0
            y: Math.round(week.nowMinutes / 60 * week.hourHeight)
            z: 3
            width: flick.width
            Rectangle {
                x: Look.gutter - Look.gutterEnd - width + 0.5
                y: -height / 2 + 1
                width: nowLabel.implicitWidth + 13
                height: 16
                radius: 8
                color: Look.red
                Label {
                    id: nowLabel
                    anchors.centerIn: parent
                    text: Logic.shortTime(Logic.timeOf(week.window.now), App.hour24).replace(/\s*[AP]M$/i, "")
                    font.pixelSize: 10
                    weight: 700
                    color: Look.todayInk
                }
            }
            Rectangle {
                x: Look.gutter
                y: -0.5
                width: Math.max(0, week.gridRight - x)
                height: 2
                color: Look.red
                opacity: Look.dark ? 0.24 : 0.085
            }
            Rectangle {
                x: week.columnX(Math.max(0, week.todayColumn))
                y: -0.5
                width: Math.min(week.gridRight, week.columnX(Math.max(0, week.todayColumn) + 1)) - x
                height: 2
                color: Look.red
            }
            Rectangle {
                x: week.columnX(Math.max(0, week.todayColumn)) - 3.5
                y: -3.5
                width: 8
                height: 8
                radius: 4
                color: Look.red
            }
        }
    }

    ScrollTrack {
        id: scrollTrack
        flickable: flick
        anchors.top: undefined
        anchors.bottom: undefined
        anchors.right: undefined
        x: week.columnsRight - width
        y: flick.y
        height: flick.height
        // AppKit NSScrollView in Calendar spans the floating weekday/all-day header inset
        // (hoursTop) above the hour grid, so knob proportion = (height + hoursTop) / contentHeight.
        readonly property real insetRatio: Math.min(1, (flick.height + week.hoursTop) / Math.max(1, flick.contentHeight))
        size: insetRatio
        position: flick.contentHeight <= flick.height ? 0 : (flick.contentY / (flick.contentHeight - flick.height)) * (1 - insetRatio)
        topPad: 4
        bottomPad: week.single ? 3 : 10.5
        rightPad: week.single ? 4 : 3
    }
    }
}
