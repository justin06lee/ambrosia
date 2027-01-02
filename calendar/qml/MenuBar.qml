import QtQuick
import Qt.labs.platform as Platform
import Calendar

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Reminders' MenuBar.qml): a Mac's Calendar's rows,
// those with something behind them here. Ctrl is Command here; the
// window's own shortcuts take the keys (Shortcuts.qml), and its act runs
// each once.
Platform.MenuBar {
    id: bar

    required property var calendar
    // An event is chosen (not a reminder: that is Reminders' to change).
    readonly property bool one: calendar.oneEvent
    readonly property var field: calendar.field

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.calendar.shellOpen = true
        onAboutToHide: bar.calendar.shellOpen = false
        title: qsTr("Calendar")
        Platform.MenuItem { text: qsTr("About Calendar"); onTriggered: About.show("Calendar", "org.ambrosia.calendar") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.calendar.act("settings", bar.calendar.showSettings) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.calendar.menusOpen += 1
        onAboutToHide: bar.calendar.menusOpen = Math.max(0, bar.calendar.menusOpen - 1)
    }
    component View: Platform.MenuItem {
        property string by
        checkable: true
        checked: bar.calendar.view === by
        onTriggered: bar.calendar.act(by, () => bar.calendar.show(by))
    }

    Platform.FileDialog {
        id: importer
        title: qsTr("Import")
        fileMode: Platform.FileDialog.OpenFiles
        nameFilters: ["Calendar files (*.ics)", "All files (*)"]
        onAccepted: bar.calendar.takeIn(files.map(file => App.readFile(file)).filter(file => file.text !== undefined))
    }
    Platform.FolderDialog {
        id: archiveImporter
        title: qsTr("Import Calendar Archive")
        onAccepted: bar.calendar.takeIn(App.readArchive(folder))
    }
    // Export: the chosen event, or a calendar, as an .ics elsewhere (a
    // Save panel the App opens, on the event's or the calendar's name).
    function exportNow() {
        const what = bar.calendar.exportWhat();
        if (what !== null)
            App.exportTo(bar.calendar, what.name, what.text);
    }
    function exportArchiveNow() {
        bar.calendar.exportArchiveNow();
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Event"); shortcut: "Ctrl+N"; onTriggered: bar.calendar.act("new", () => bar.calendar.newEvent()) }
        Platform.MenuItem { text: qsTr("New Reminder"); shortcut: "Ctrl+Shift+N"; onTriggered: bar.calendar.act("newReminder", () => bar.calendar.newReminder()) }
        Platform.MenuItem { text: qsTr("New Calendar"); shortcut: "Ctrl+Alt+N"; onTriggered: bar.calendar.act("newCalendar", bar.calendar.newCalendar) }
        Platform.MenuItem { text: qsTr("New Calendar Subscription…"); shortcut: "Ctrl+Alt+S"; onTriggered: bar.calendar.act("subscribe", bar.calendar.newSubscription) }
        Platform.MenuItem { text: qsTr("Add Holiday Calendar…"); onTriggered: bar.calendar.act("addHoliday", bar.calendar.openAddHoliday) }
        Platform.MenuItem { text: qsTr("Publish Calendar…"); enabled: false; onTriggered: bar.calendar.act("publish", bar.calendar.openPublish) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Import…"); onTriggered: importer.open() }
        Platform.MenuItem { text: qsTr("Import Calendar Archive…"); onTriggered: archiveImporter.open() }
        Menu {
            title: qsTr("Export")
            Platform.MenuItem { text: bar.one ? qsTr("Export Event…") : qsTr("Export…"); onTriggered: bar.exportNow() }
            Platform.MenuItem { text: qsTr("Calendar Archive…"); onTriggered: bar.exportArchiveNow() }
        }
        Menu {
            title: qsTr("Share")
            enabled: bar.calendar.chosenEvent !== null
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("messages") }
            Platform.MenuItem { text: qsTr("Notes"); enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; onTriggered: bar.calendar.act("print", bar.calendar.printCurrent) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.calendar.act("close", bar.calendar.close) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        // In a field the words typed are undone; elsewhere the last change.
        Platform.MenuItem {
            text: bar.field === null && bar.calendar.undoLabel !== "" ? qsTr("Undo %1").arg(bar.calendar.undoLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canUndo) : bar.calendar.undone.length > 0
            onTriggered: bar.calendar.act("undo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.undo() : undefined) : bar.calendar.undo())
        }
        Platform.MenuItem {
            text: bar.field === null && bar.calendar.redoLabel !== "" ? qsTr("Redo %1").arg(bar.calendar.redoLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canRedo) : bar.calendar.redone.length > 0
            onTriggered: bar.calendar.act("redo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.redo() : undefined) : bar.calendar.redo())
        }
        Platform.MenuSeparator {}
        // In a field, its words; elsewhere the chosen event, put down on
        // the day clicked on.
        readonly property bool secretField: !!(bar.field && (bar.field.echoMode === TextInput.Password || bar.field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly ? bar.field.cut() : undefined) : bar.calendar.act("cut", bar.calendar.cutEvent)
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: bar.field !== null ? (!editMenu.secretField && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField ? bar.field.copy() : undefined) : bar.calendar.act("copy", bar.calendar.copyEvent)
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: bar.field !== null ? (!bar.field.readOnly && Boolean(bar.field.canPaste)) : (bar.calendar.clip !== null)
            onTriggered: bar.field !== null ? (!bar.field.readOnly ? bar.field.paste() : undefined) : bar.calendar.act("paste", bar.calendar.pasteEvent)
        }
        Platform.MenuItem { text: qsTr("Delete"); enabled: (bar.one || bar.calendar.chosenReminder) && bar.field === null; onTriggered: bar.calendar.deleteChosen() }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: bar.field !== null; onTriggered: bar.field.selectAll() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Duplicate"); shortcut: "Ctrl+D"; enabled: !bar.calendar.alertOpen && bar.one; onTriggered: bar.calendar.act("duplicate", bar.calendar.duplicate) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.calendar.chosenReminder ? qsTr("Edit Reminder") : qsTr("Edit Event"); shortcut: "Ctrl+E"; enabled: bar.one || bar.calendar.chosenReminder; onTriggered: bar.calendar.act("edit", bar.calendar.editEvent) }
        Platform.MenuItem {
            text: bar.calendar.chosenReminder && bar.calendar.chosenEvent?.done ? qsTr("Mark as Not Completed") : qsTr("Mark as Completed")
            shortcut: "Ctrl+Shift+C"
            enabled: bar.calendar.chosenReminder
            onTriggered: bar.calendar.act("tick", bar.calendar.toggleReminder)
        }
        Platform.MenuItem {
            text: qsTr("Get Info")
            shortcut: "Ctrl+I"
            enabled: bar.one || (bar.calendar.listChosen !== "" && bar.calendar.sidebarShown)
            onTriggered: bar.calendar.act("info", bar.calendar.showInfo)
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Speech")
            Platform.MenuItem {
                text: qsTr("Start Speaking")
                enabled: bar.field !== null ? bar.field.selectedText !== "" : (bar.calendar.chosenEvent !== null)
                onTriggered: {
                    const ev = bar.calendar.chosenEvent;
                    const text = bar.field !== null ? bar.field.selectedText
                        : (ev ? [ev.title, ev.location, ev.notes].filter(s => s && String(s).trim() !== "").join(". ") : "");
                    if (text !== "") App.speak(text);
                }
            }
            Platform.MenuItem {
                text: qsTr("Stop Speaking")
                enabled: App.speaking
                onTriggered: App.stopSpeaking()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find"); shortcut: "Ctrl+F"; onTriggered: bar.calendar.act("search", bar.calendar.search) }
    }
    Menu {
        title: qsTr("View")
        View { text: qsTr("By Day"); by: "day"; shortcut: "Ctrl+1" }
        View { text: qsTr("By Week"); by: "week"; shortcut: "Ctrl+2" }
        View { text: qsTr("By Month"); by: "month"; shortcut: "Ctrl+3" }
        View { text: qsTr("By Year"); by: "year"; shortcut: "Ctrl+4" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Next"); shortcut: "Ctrl+Right"; onTriggered: bar.calendar.act("next", () => bar.calendar.go(1)) }
        Platform.MenuItem { text: qsTr("Previous"); shortcut: "Ctrl+Left"; onTriggered: bar.calendar.act("previous", () => bar.calendar.go(-1)) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Go to Today"); shortcut: "Ctrl+T"; onTriggered: bar.calendar.act("today", bar.calendar.goToday) }
        Platform.MenuItem { text: qsTr("Go to Date…"); shortcut: "Ctrl+Shift+T"; onTriggered: bar.calendar.act("date", bar.calendar.goToDate) }
        Platform.MenuItem { text: qsTr("Refresh Calendars"); shortcut: "Ctrl+R"; onTriggered: bar.calendar.act("refreshSubs", bar.calendar.refreshSubscriptions) }
        Platform.MenuItem { text: qsTr("Time Zone…"); onTriggered: bar.calendar.act("timeZone", bar.calendar.pickTimeZone) }
        Platform.MenuItem {
            text: qsTr("Go to Next Occurrence")
            shortcut: "Ctrl+]"
            enabled: bar.calendar.chosenRepeats
            onTriggered: bar.calendar.act("nextOccurrence", () => bar.calendar.goOccurrence(1))
        }
        Platform.MenuItem {
            text: qsTr("Go to Previous Occurrence")
            shortcut: "Ctrl+["
            enabled: bar.calendar.chosenRepeats
            onTriggered: bar.calendar.act("previousOccurrence", () => bar.calendar.goOccurrence(-1))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.calendar.sidebarShown ? qsTr("Hide Calendar List") : qsTr("Show Calendar List")
            shortcut: "Meta+Ctrl+S"
            onTriggered: bar.calendar.act("sidebar", bar.calendar.toggleSidebar)
        }
        Platform.MenuItem {
            text: qsTr("Show Week Numbers")
            checkable: true
            checked: Prefs.weekNumbers
            onTriggered: Prefs.weekNumbers = !Prefs.weekNumbers
        }
        Platform.MenuItem {
            text: qsTr("Show Birthdays Calendar")
            checkable: true
            checked: Prefs.showBirthdays
            onTriggered: Prefs.showBirthdays = !Prefs.showBirthdays
        }
        Platform.MenuItem {
            text: qsTr("Show Holidays Calendar")
            checkable: true
            checked: Prefs.showHolidays
            onTriggered: Prefs.showHolidays = !Prefs.showHolidays
        }
        Platform.MenuSeparator {}
        // (While Reminders has lists.)
        Platform.MenuItem {
            visible: bar.calendar.reminderLists.length > 0
            text: qsTr("Show Completed Reminders")
            checkable: true
            checked: Prefs.doneReminders
            onTriggered: Prefs.doneReminders = !Prefs.doneReminders
        }
        Platform.MenuSeparator { visible: bar.calendar.reminderLists.length > 0 }
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem {
            text: bar.calendar.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen")
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.calendar.visibility === Window.FullScreen ? bar.calendar.showNormal() : bar.calendar.showFullScreen()
        }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.calendar.act("minimize", bar.calendar.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.calendar.toggleZoom() }
    }
}
