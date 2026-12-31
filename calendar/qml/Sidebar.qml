import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// The calendar list, down the window's left side when its button is lit:
// each calendar with a box in its color (ticked: its events show) and its
// name, which two clicks change in place; under Other, while Reminders
// has lists, Scheduled Reminders (ticked: reminders with a day show
// among the events); under a rule at the bottom a small month, a click
// on whose days shows that day.
Rectangle {
    id: sidebar

    required property var window
    readonly property bool front: window.looksActive
    property var stableOrder: []
    function syncStableOrder() {
        if (window && window.renaming === "")
            stableOrder = window.order || [];
    }
    Connections {
        target: sidebar.window
        function onOrderChanged() { sidebar.syncStableOrder(); }
        function onRenamingChanged() { sidebar.syncStableOrder(); }
    }
    Component.onCompleted: syncStableOrder()
    // The month the small month shows: the view's, until its chevrons
    // turn it.
    property string month: window.day

    color: Look.sidebarFill
    topLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : window.corner
    bottomLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : window.corner
    topRightRadius: sidebar.LayoutMirroring.enabled ? window.corner : 0
    bottomRightRadius: sidebar.LayoutMirroring.enabled ? window.corner : 0

    // Calendar id under sidebar-local (sx, sy) for dragging events onto a calendar.
    function calendarAt(sx, sy) {
        if (!visible || sx < 0 || sx > width)
            return "";
        const top = Look.toolbar + Look.listRow;
        const idx = Math.floor((sy - top) / Look.listRow);
        const list = stableOrder && stableOrder.length > 0 ? stableOrder : window.order;
        if (idx >= 0 && idx < list.length)
            return list[idx].id;
        return "";
    }

    Connections {
        target: sidebar.window
        function onDayChanged() { sidebar.month = sidebar.window.day; }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            sidebar.window.listChosen = "";
            sidebar.window.takeKeys();
            if (mouse.button === Qt.RightButton) {
                menu.about = "";
                menu.open();
            }
        }
    }

    Column {
        id: column
        y: Look.toolbar
        width: parent.width

        Item {
            width: column.width
            height: Look.listRow
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.listHeadX
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("On My Computer")
                style: Theme.text.footnote
                font.weight: 600
                color: Look.second
                opacity: sidebar.front ? 1 : 0.7
            }
        }

        Repeater {
            model: sidebar.stableOrder

            Item {
                id: row
                required property var modelData
                readonly property bool chosen: sidebar.window.listChosen === modelData.id
                readonly property bool renaming: sidebar.window.renaming !== "" && sidebar.window.renaming === modelData.id
                readonly property bool shown: !sidebar.window.hidden.includes(modelData.id)

                width: column.width
                height: Look.listRow
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.name

                Rectangle {
                    visible: row.chosen || sidebar.window.dragHoverCalId === row.modelData.id
                    x: Look.sidebarInset
                    y: 1
                    width: parent.width - 2 * Look.sidebarInset
                    height: parent.height - 2
                    radius: 10
                    color: sidebar.window.dragHoverCalId === row.modelData.id
                        ? Qt.alpha(Theme.accent.bg, 0.16)
                        : Look.sidebarChosen
                    border.width: sidebar.window.dragHoverCalId === row.modelData.id ? 1.5 : 0
                    border.color: Theme.accent.bg
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        sidebar.window.listChosen = row.modelData.id;
                        sidebar.window.takeKeys();
                        if (mouse.button === Qt.RightButton) {
                            menu.about = row.modelData.id;
                            menu.open();
                        }
                    }
                    onDoubleClicked: sidebar.window.renaming = row.modelData.id
                }
                // The box: ticked, the calendar's events show.
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listBoxX
                    anchors.verticalCenter: parent.verticalCenter
                    width: Look.listBox
                    height: Look.listBox
                    radius: 4.5
                    color: !row.shown ? "transparent" : sidebar.front ? row.modelData.color : Look.boxOff
                    border.width: row.shown ? 0 : 1.5
                    border.color: sidebar.front ? row.modelData.color : Look.boxOff
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: qsTr("Show %1").arg(row.modelData.name)
                    Accessible.checked: row.shown
                    Glyph {
                        visible: row.shown
                        anchors.centerIn: parent
                        name: "check"
                        size: 12
                        color: sidebar.front ? "white" : Look.sidebarFill
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5
                        onClicked: sidebar.window.setShown(row.modelData.id, !row.shown)
                    }
                }
                Label {
                    visible: !row.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sidebarInset + 6
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: row.modelData.name
                    color: sidebar.front ? Look.text : Look.textInactive
                }
                // The name, being changed.
                Loader {
                    active: row.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX - 5
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sidebarInset + 4
                    height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: Rectangle {
                        radius: 5
                        color: Look.field
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -2.5
                            radius: 7.5
                            color: "transparent"
                            border.width: 2.5
                            border.color: Look.focusRing
                        }
                        TextInput {
                            id: input
                            x: 5
                            width: parent.width - 10
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            text: row.modelData.name
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Look.text
                            selectionColor: Look.selection
                            selectedTextColor: Look.text
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            Accessible.role: Accessible.EditableText
                            Accessible.name: qsTr("Calendar name")
                            property bool done: false
                            function finish(keep) {
                                if (done)
                                    return;
                                done = true;
                                sidebar.window.renameCalendar(row.modelData.id, keep ? text : "");
                                sidebar.window.takeKeys();
                            }
                            Component.onCompleted: {
                                forceActiveFocus();
                                selectAll();
                            }
                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(false); }
                            // (Not as it goes away: nothing else is there by then.)
                            onActiveFocusChanged: if (!activeFocus && !done && sidebar.window.active) finish(true)
                        }
                    }
                }
            }
        }

        // Other: Birthdays, US Holidays and Scheduled Reminders.
        Item {
            visible: sidebar.window.reminderLists.length > 0 || Prefs.showHolidays || Prefs.showBirthdays
            width: column.width
            height: Look.listRow
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.listHeadX
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Other")
                style: Theme.text.footnote
                font.weight: 600
                color: Look.second
                opacity: sidebar.front ? 1 : 0.7
            }
        }
        Item {
            id: birthdaysRow
            readonly property bool shown: sidebar.window.birthdaysShown
            readonly property color tint: Logic.birthdaysColor
            visible: Prefs.showBirthdays
            width: column.width
            height: Look.listRow
            Accessible.role: Accessible.ListItem
            Accessible.name: qsTr("Birthdays")
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Look.listBoxX
                anchors.verticalCenter: parent.verticalCenter
                width: Look.listBox
                height: Look.listBox
                radius: 4.5
                color: !birthdaysRow.shown ? "transparent" : sidebar.front ? birthdaysRow.tint : Look.boxOff
                border.width: birthdaysRow.shown ? 0 : 1.5
                border.color: sidebar.front ? birthdaysRow.tint : Look.boxOff
                Accessible.role: Accessible.CheckBox
                Accessible.name: qsTr("Show Birthdays")
                Accessible.checked: birthdaysRow.shown
                Glyph {
                    visible: birthdaysRow.shown
                    anchors.centerIn: parent
                    name: "check"
                    size: 12
                    color: sidebar.front ? "white" : Look.sidebarFill
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    onClicked: sidebar.window.setShown(Logic.birthdaysId, !birthdaysRow.shown)
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.listTextX
                anchors.right: parent.right
                anchors.rightMargin: Look.sidebarInset + 6
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: qsTr("Birthdays")
                color: sidebar.front ? Look.text : Look.textInactive
            }
            MouseArea {
                anchors { left: parent.left; leftMargin: Look.listTextX; right: parent.right; top: parent.top; bottom: parent.bottom }
                acceptedButtons: Qt.RightButton
                onClicked: {
                    specialMenu.kind = "birthdays";
                    specialMenu.open();
                }
            }
        }
        Item {
            id: holidaysRow
            readonly property bool shown: sidebar.window.holidaysShown
            readonly property color tint: Logic.holidaysColor
            visible: Prefs.showHolidays
            width: column.width
            height: Look.listRow
            Accessible.role: Accessible.ListItem
            Accessible.name: qsTr("US Holidays")
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Look.listBoxX
                anchors.verticalCenter: parent.verticalCenter
                width: Look.listBox
                height: Look.listBox
                radius: 4.5
                color: !holidaysRow.shown ? "transparent" : sidebar.front ? holidaysRow.tint : Look.boxOff
                border.width: holidaysRow.shown ? 0 : 1.5
                border.color: sidebar.front ? holidaysRow.tint : Look.boxOff
                Accessible.role: Accessible.CheckBox
                Accessible.name: qsTr("Show US Holidays")
                Accessible.checked: holidaysRow.shown
                Glyph {
                    visible: holidaysRow.shown
                    anchors.centerIn: parent
                    name: "check"
                    size: 12
                    color: sidebar.front ? "white" : Look.sidebarFill
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    onClicked: sidebar.window.setShown(Logic.holidaysId, !holidaysRow.shown)
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.listTextX
                anchors.right: parent.right
                anchors.rightMargin: Look.sidebarInset + 6
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: qsTr("US Holidays")
                color: sidebar.front ? Look.text : Look.textInactive
            }
        }
        Item {
            id: reminders
            readonly property bool shown: sidebar.window.remindersShown
            // (Reminders' own blue.)
            readonly property color tint: "#007AFF"
            visible: sidebar.window.reminderLists.length > 0
            width: column.width
            height: Look.listRow
            Accessible.role: Accessible.ListItem
            Accessible.name: qsTr("Scheduled Reminders")
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Look.listBoxX
                anchors.verticalCenter: parent.verticalCenter
                width: Look.listBox
                height: Look.listBox
                radius: 4.5
                color: !reminders.shown ? "transparent" : sidebar.front ? reminders.tint : Look.boxOff
                border.width: reminders.shown ? 0 : 1.5
                border.color: sidebar.front ? reminders.tint : Look.boxOff
                Accessible.role: Accessible.CheckBox
                Accessible.name: qsTr("Show Scheduled Reminders")
                Accessible.checked: reminders.shown
                Glyph {
                    visible: reminders.shown
                    anchors.centerIn: parent
                    name: "check"
                    size: 12
                    color: sidebar.front ? "white" : Look.sidebarFill
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    onClicked: sidebar.window.setShown(Logic.remindersId, !reminders.shown)
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.listTextX
                anchors.right: parent.right
                anchors.rightMargin: Look.sidebarInset + 6
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: qsTr("Scheduled Reminders")
                color: sidebar.front ? Look.text : Look.textInactive
            }
            MouseArea {
                anchors { left: parent.left; leftMargin: Look.listTextX; right: parent.right; top: parent.top; bottom: parent.bottom }
                acceptedButtons: Qt.RightButton
                onClicked: {
                    specialMenu.kind = "reminders";
                    specialMenu.open();
                }
            }
        }
    }

    // The small month, under its rule.
    Item {
        id: foot
        y: parent.height - Look.miniHeight
        width: parent.width
        height: Look.miniHeight
        visible: y > column.y + column.height
        Rectangle { x: Look.sidebarInset; width: parent.width - 2 * Look.sidebarInset; height: 1; color: Look.sidebarEdge }
        MouseArea { anchors.fill: parent }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 25 - height / 2 + 9
            text: Logic.localeMonth(Number(sidebar.month.slice(5, 7)) - 1, false) + " " + sidebar.month.slice(0, 4)
            font.weight: 600
            color: sidebar.front ? Look.second : Look.textInactive
        }
        component Turn: Item {
            id: turn
            property string glyph
            property int by
            y: 18
            width: 36
            height: 35
            Accessible.role: Accessible.Button
            Accessible.name: by < 0 ? qsTr("Previous Month") : qsTr("Next Month")
            Glyph {
                anchors.centerIn: parent
                name: turn.glyph
                size: 13
                color: sidebar.front ? Look.second : Look.glyphInactive
            }
            MouseArea { anchors.fill: parent; onClicked: sidebar.month = Logic.stepped("month", sidebar.month, turn.by) }
        }
        Turn { anchors.left: parent.left; anchors.leftMargin: 10; glyph: "chevronLeft"; by: -1 }
        Turn { anchors.right: parent.right; anchors.rightMargin: 10; glyph: "chevronRight"; by: 1 }
        MiniMonth {
            x: 14
            y: 55
            window: sidebar.window
            month: sidebar.month
            alwaysRed: true
            onPicked: (day) => sidebar.window.goTo(day)
            onOpened: (day) => sidebar.window.goTo(day, "day")
        }
    }

    // The list's edge.
    Rectangle {
        anchors.right: parent.right
        width: 0.5
        height: parent.height
        color: Look.sidebarEdge
    }

    Platform.Menu {
        id: menu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        // The calendar it is about, or none (a click on nothing).
        property string about: ""
        readonly property var aboutCal: about !== "" ? sidebar.window.calendarOf(about) : null
        Platform.MenuItem { visible: menu.about !== ""; text: qsTr("Get Info"); onTriggered: sidebar.window.calendarInfo(menu.about) }
        Platform.MenuItem { visible: menu.about !== ""; text: qsTr("Rename"); onTriggered: sidebar.window.renaming = menu.about }
        Platform.Menu {
            id: colorMenu
            title: qsTr("Color")
            visible: menu.about !== ""
            Instantiator {
                model: Logic.colors
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: Boolean(menu.aboutCal) && menu.aboutCal.color === modelData.value
                    onTriggered: sidebar.window.setCalendarColor(menu.about, modelData.value)
                }
                onObjectAdded: (index, object) => colorMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => colorMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator { visible: menu.about !== "" }
        Platform.MenuItem {
            visible: menu.about !== "" && sidebar.window.calendars.length > 1
            text: qsTr("Show Only This Calendar")
            onTriggered: sidebar.window.showOnlyCalendar(menu.about)
        }
        Platform.MenuItem {
            visible: sidebar.window.hidden.length > 0
            text: qsTr("Show All Calendars")
            onTriggered: sidebar.window.showAllCalendars()
        }
        Platform.MenuItem { visible: menu.about !== ""; text: qsTr("Export…"); onTriggered: sidebar.window.exportCalendarById(menu.about) }
        Platform.MenuItem { visible: menu.about !== ""; text: qsTr("Delete"); enabled: sidebar.window.calendars.length > 1; onTriggered: sidebar.window.deleteCalendar(menu.about) }
        Platform.MenuSeparator { visible: menu.about !== "" }
        Platform.MenuItem { text: qsTr("New Calendar"); onTriggered: sidebar.window.newCalendar() }
        Platform.MenuItem { text: qsTr("New Calendar Subscription…"); onTriggered: sidebar.window.newSubscription() }
    }

    Platform.Menu {
        id: specialMenu
        property string kind: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Get Info")
            onTriggered: {
                if (specialMenu.kind === "reminders") sidebar.window.openRemindersInfo();
                else sidebar.window.openBirthdaysInfo();
            }
        }
        Platform.MenuItem {
            visible: specialMenu.kind === "reminders"
            text: qsTr("Open Reminders")
            onTriggered: App.openReminders()
        }
    }
}
