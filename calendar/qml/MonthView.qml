import QtQuick
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// A month: the weekdays' names over six weeks of days (Look.qml has the
// measures). An event that lasts whole days, or more than one, is a bar
// across its days; one with a time is a dot, its title and its time. A
// click chooses one, two open its card, and it is dragged to another day;
// two clicks on a day make an event of that day. A day with more than
// fit says how many more: a click shows the day. A reminder is a line
// with its circle, which a click ticks; two clicks open Reminders. With
// the Settings' week numbers, each week's stands at its left.
Item {
    id: month

    required property var window
    readonly property bool front: window.looksActive
    readonly property var weeks: window.weeks
    readonly property string prefix: window.day.slice(0, 7)
    readonly property real gridTop: Look.monthHead + 1
    // The room the weeks' numbers take at the left.
    readonly property real lead: Prefs.weekNumbers ? 26 : 0
    readonly property real rowHeight: Math.max(1, (height - gridTop) / 6)
    // How many events a day has room for.
    readonly property int rows: Math.max(1, Math.floor((rowHeight - Look.monthEventsTop - 1) / Look.monthPitch))
    // Every week's bars and lines, and its "more".
    readonly property var items: {
        const out = [];
        if (!visible)
            return out;
        weeks.forEach((days, week) => {
            const laid = Logic.weekLayout(days, window.events, rows);
            for (const item of laid.items)
                out.push(Object.assign({ week: week, more: 0 }, item));
            laid.more.forEach((count, column) => {
                if (count > 0)
                    out.push({ week: week, more: count, column: column, span: 1, slot: rows - 1, bar: false, day: days[column], shown: null });
            });
        });
        return out;
    }
    // An event being dragged, the day it was taken from and the day it
    // is over.
    property string dragging: ""
    property string dragFrom: ""
    property string dragTo: ""

    function columnX(column) {
        return lead + Math.round(column * (width - lead) / 7);
    }
    function rowY(row) {
        return Math.round(gridTop + row * rowHeight);
    }
    function dayAt(x, y) {
        const colW = Math.max(1, (width - lead) / 7);
        const column = Math.max(0, Math.min(6, Math.floor((x - lead) / colW)));
        const row = Math.max(0, Math.min(5, Math.floor((y - gridTop) / Math.max(1, rowHeight))));
        return weeks[row]?.[column] ?? window.day;
    }
    function itemRect(item) {
        const x = columnX(item.column), right = columnX(item.column + item.span);
        return Qt.rect(x + 1, rowY(item.week) + Look.monthEventsTop + item.slot * Look.monthPitch, right - x - 2, Look.monthEvent);
    }
    // Where an event stands (its first piece), or null.
    function rectOf(key) {
        const item = items.find(each => each.shown !== null && each.shown.key === key);
        return item === undefined ? null : itemRect(item);
    }

    // The weekdays' names, each ending short of its column's right.
    Repeater {
        model: 7
        Label {
            required property int index
            readonly property int weekday: (month.window.firstWeekday + index) % 7
            x: month.columnX(index + 1) - Look.monthNameEnd - width
            y: Look.monthNameBase - baselineOffset
            text: Logic.localeWeekday(weekday, "short")
            font.pixelSize: 13
            color: weekday === 0 || weekday === 6 ? Look.weekend : Look.text
        }
    }

    // The days.
    Repeater {
        model: 42
        Rectangle {
            id: cell
            required property int index
            readonly property int row: Math.floor(index / 7)
            readonly property int column: index % 7
            readonly property string day: month.weeks[row]?.[column] ?? ""
            readonly property int weekday: (month.window.firstWeekday + column) % 7
            readonly property bool weekend: weekday === 0 || weekday === 6
            readonly property bool here: day.startsWith(month.prefix)
            readonly property bool today: day === month.window.today
            x: month.columnX(column)
            y: month.rowY(row)
            width: month.columnX(column + 1) - x
            height: month.rowY(row + 1) - y
            color: day === month.window.picked ? Look.cellPicked : weekend ? Look.cellWeekend : Look.cell
            Accessible.role: Accessible.Cell
            Accessible.name: day

            Label {
                visible: Prefs.alternateCalendar
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: number.left
                anchors.rightMargin: 4
                y: Look.dayNumberTop + 2
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: Prefs.alternateCalendar ? Logic.alternateDayLabel(cell.day, Prefs.alternateCalendarKind) : ""
                font.pixelSize: 10
                color: Look.otherMonth
            }
            Rectangle {
                id: todayDisc
                visible: cell.today
                anchors.right: parent.right
                anchors.rightMargin: Look.todayDiscEnd
                y: Look.todayDiscTop
                width: Math.max(Look.todayDisc, number.implicitWidth + 12)
                height: Look.todayDisc
                radius: height / 2
                color: month.front ? Look.red : Look.todayOff
            }
            Label {
                id: number
                // (Today's stands in the middle of its disc.)
                anchors.horizontalCenter: cell.today ? todayDisc.horizontalCenter : undefined
                anchors.right: cell.today ? undefined : parent.right
                anchors.rightMargin: Look.dayNumberEnd
                y: Look.dayNumberTop
                text: {
                    const m = Number(cell.day.slice(5, 7));
                    const d = Number(cell.day.slice(8)) || "";
                    const isFirst = cell.day.endsWith("-01") && m >= 1 && m <= 12;
                    if (Qt.locale().name.toLowerCase().startsWith("ko"))
                        return isFirst ? (Logic.localeMonth(m - 1, true) + " " + d + "일") : String(d);
                    const mon = isFirst ? (Logic.localeMonth(m - 1, true) + " ") : "";
                    return mon + d;
                }
                font.pixelSize: Look.dayNumberSize
                font.weight: cell.today ? 600 : 400
                color: cell.today ? Look.todayInk : !cell.here ? Look.otherMonth : cell.weekend ? Look.weekend : Look.text
            }
        }
    }
    // The weeks' numbers, each level with its days' numbers.
    Rectangle {
        visible: month.lead > 0
        y: month.gridTop
        width: month.lead
        height: parent.height - y
        color: Look.cell
        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Look.line }
    }
    Repeater {
        model: month.lead > 0 ? 6 : 0
        Label {
            required property int index
            x: (month.lead - width) / 2
            y: month.rowY(index) + Look.dayNumberTop + 3
            text: Logic.weekNumber(month.weeks[index]?.[0] ?? month.window.day, month.window.firstWeekday)
            font.pixelSize: 11
            color: Look.otherMonth
            Accessible.name: qsTr("Week %1").arg(text)
        }
    }
    // The lines between them, and the rule under the names.
    Repeater {
        model: 6
        Rectangle {
            required property int index
            x: month.columnX(index + 1)
            y: month.gridTop
            width: 1
            height: month.height - y
            color: Look.line
        }
    }
    Repeater {
        model: 5
        Rectangle {
            required property int index
            y: month.rowY(index + 1)
            width: month.width
            height: 1
            color: Look.line
        }
    }
    Rectangle { y: Look.monthHead; width: parent.width; height: 1; color: Look.headRule }

    // A click on a day: nothing is chosen; two make an event of it.
    MouseArea {
        x: month.lead
        y: month.gridTop
        width: parent.width - x
        height: parent.height - y
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: (mouse) => {
            if (mouse.button === Qt.RightButton)
                month.window.openDayMenu(month.dayAt(mouse.x + x, mouse.y + y), "");
        }
        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton)
                month.window.pick(month.dayAt(mouse.x + x, mouse.y + y));
        }
        onDoubleClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton)
                month.window.newEvent(month.dayAt(mouse.x + x, mouse.y + y), "");
        }
    }

    // The day an event is dragged over.
    Rectangle {
        objectName: "monthDropHighlight"
        visible: month.dragging !== "" && month.dragTo !== month.dragFrom && month.window.dragHoverCalId === ""
        readonly property int at: Math.max(0, [].concat.apply([], month.weeks).indexOf(month.dragTo))
        x: month.columnX(at % 7) + 1
        y: month.rowY(Math.floor(at / 7)) + 1
        width: month.columnX(at % 7 + 1) - x
        height: month.rowY(Math.floor(at / 7) + 1) - y
        color: "transparent"
        border.width: 2
        border.color: Theme.accent.bg
        radius: 3
        Rectangle {
            objectName: "monthDragCopyBadge"
            visible: month.window.dragCopyMode
            anchors { top: parent.top; right: parent.right; margins: 4 }
            width: 16; height: 16; radius: 8
            color: "#34c759"
            Text {
                anchors.centerIn: parent
                text: "+"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
                color: "#ffffff"
                renderType: Text.NativeRendering
            }
        }
    }

    Repeater {
        model: month.items

        Item {
            id: piece
            required property var modelData
            readonly property var shown: modelData.shown
            readonly property bool chosen: shown !== null && month.window.chosen === shown.key
            readonly property rect at: month.itemRect(modelData)
            readonly property color tint: shown?.color ?? "transparent"
            readonly property bool reminder: !!shown?.reminder

            x: at.x
            y: at.y
            width: at.width
            height: at.height
            opacity: shown !== null && month.dragging === shown.key ? 0.5 : 1
            Accessible.role: Accessible.ListItem
            Accessible.name: shown?.title ?? qsTr("%1 more").arg(modelData.more)

            // How many more the day has.
            Label {
                visible: piece.modelData.more > 0
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("%1 more…").arg(piece.modelData.more)
                font.pixelSize: 11
                color: Look.second
            }
            // A bar, or (chosen) a line's ground.
            Rectangle {
                visible: piece.shown !== null && (piece.modelData.bar || piece.chosen)
                anchors.fill: parent
                anchors.leftMargin: piece.modelData.bar && !piece.modelData.head ? -1 : 0
                anchors.rightMargin: piece.modelData.bar && !piece.modelData.tail ? -1 : 0
                topLeftRadius: !piece.modelData.bar || piece.modelData.head ? 4 : 0
                bottomLeftRadius: topLeftRadius
                topRightRadius: !piece.modelData.bar || piece.modelData.tail ? 4 : 0
                bottomRightRadius: topRightRadius
                color: Look.eventFill(piece.tint, piece.chosen)
            }
            // A line's dot.
            Rectangle {
                visible: piece.shown !== null && !piece.modelData.bar && !piece.reminder
                anchors.left: parent.left
                anchors.leftMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                radius: 3.5
                color: piece.chosen ? "#ffffff" : piece.tint
            }
            Label {
                id: when
                visible: piece.shown !== null && !piece.modelData.bar && piece.width > 90
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                text: piece.shown !== null && !piece.shown.allDay ? Logic.shortTime(piece.shown.start.time, App.hour24) : ""
                font.pixelSize: 11
                color: piece.chosen ? "#ffffff" : Look.second
            }
            Label {
                visible: piece.shown !== null
                anchors.left: parent.left
                anchors.leftMargin: piece.modelData.bar ? 6 : piece.reminder ? 19 : 17
                anchors.right: when.visible ? when.left : parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: piece.shown?.title ?? ""
                textFormat: Text.PlainText
                font.pixelSize: 12
                font.weight: piece.modelData.bar ? 600 : 500
                color: piece.modelData.bar ? Look.eventInk(piece.tint, piece.chosen) : piece.chosen ? "#ffffff"
                     : piece.shown?.done ? Look.second : month.front ? Look.text : Look.textInactive
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property real fromX: 0
                property real fromY: 0
                function over(mouse) {
                    const point = mapToItem(month, mouse.x, mouse.y);
                    return month.dayAt(point.x, point.y);
                }
                onPressed: (mouse) => {
                    if (piece.shown === null)
                        return;
                    if (mouse.button === Qt.RightButton) {
                        month.window.openEventMenu(piece.shown.key);
                        return;
                    }
                    fromX = mouse.x;
                    fromY = mouse.y;
                    month.dragFrom = over(mouse);
                    month.window.dragAborted = false;
                    month.window.dragCopyMode = false;
                    month.window.choose(piece.shown.key);
                    month.window.takeKeys();
                }
                onPositionChanged: (mouse) => {
                    if (piece.shown === null || !pressed || !(mouse.buttons & Qt.LeftButton) || month.window.dragAborted)
                        return;
                    if (!month.window.canDragEvent(piece.shown.key))
                        return;
                    if (month.dragging === "" && Math.abs(mouse.x - fromX) + Math.abs(mouse.y - fromY) > 6) {
                        month.dragging = piece.shown.key;
                        if (!piece.reminder)
                            month.window.dragEventKey = piece.shown.key;
                    }
                    if (month.dragging !== "") {
                        month.dragTo = over(mouse);
                        month.window.dragCopyMode = !piece.reminder && !!(mouse.modifiers & Qt.AltModifier);
                        if (!piece.reminder)
                            month.window.updateSidebarDrop(this, mouse.x, mouse.y);
                    }
                }
                onReleased: (mouse) => {
                    const aborted = month.window.dragAborted;
                    const key = month.dragging, by = key === "" ? 0 : Logic.daysBetween(month.dragFrom, month.dragTo);
                    const copy = !piece.reminder && !!(mouse.modifiers & Qt.AltModifier);
                    month.dragging = "";
                    month.dragTo = "";
                    month.window.dragAborted = false;
                    if (aborted) {
                        month.window.cancelSidebarDrop();
                        return;
                    }
                    if (key !== "" && !piece.reminder && month.window.finishSidebarDrop(key, copy))
                        return;
                    month.window.cancelSidebarDrop();
                    if (key !== "" && by !== 0) {
                        if (copy)
                            Qt.callLater(month.window.duplicateBy, key, by, 0);
                        else
                            Qt.callLater(month.window.moveBy, key, by, 0);
                    }
                }
                onCanceled: {
                    month.dragging = "";
                    month.window.cancelSidebarDrop();
                }
                onClicked: {
                    if (piece.modelData.more > 0)
                        month.window.goTo(piece.modelData.day, "day");
                }
                onDoubleClicked: {
                    if (piece.shown !== null)
                        month.window.openCard(piece.shown.key, false);
                }
            }
            // A reminder's circle (over the rest: a click ticks it).
            Tick {
                visible: piece.reminder
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                tint: piece.tint
                done: !!piece.shown?.done
                chosen: piece.chosen
                onToggled: if (piece.shown) month.window.tickReminder(piece.shown.key)
            }
        }
    }
}
