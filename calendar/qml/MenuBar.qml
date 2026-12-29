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
        title: "Calendar"
        Platform.MenuItem { text: "About Calendar"; onTriggered: About.show("Calendar", "org.ambrosia.calendar") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: bar.calendar.act("settings", bar.calendar.showSettings) }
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
        title: "Import"
        fileMode: Platform.FileDialog.OpenFiles
        nameFilters: ["Calendar files (*.ics)", "All files (*)"]
        onAccepted: bar.calendar.takeIn(files.map(file => App.readFile(file)).filter(file => file.text !== undefined))
    }
    Platform.FolderDialog {
        id: archiveImporter
        title: "Import Calendar Archive"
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
        title: "File"
        Platform.MenuItem { text: "New Event"; shortcut: "Ctrl+N"; onTriggered: bar.calendar.act("new", () => bar.calendar.newEvent()) }
        Platform.MenuItem { text: "New Reminder"; shortcut: "Ctrl+Shift+N"; onTriggered: bar.calendar.act("newReminder", () => bar.calendar.newReminder()) }
        Platform.MenuItem { text: "New Calendar"; shortcut: "Ctrl+Alt+N"; onTriggered: bar.calendar.act("newCalendar", bar.calendar.newCalendar) }
        Platform.MenuItem { text: "New Calendar Subscription…"; shortcut: "Ctrl+Alt+S"; onTriggered: bar.calendar.act("subscribe", bar.calendar.newSubscription) }
        Platform.MenuItem { text: "Add Holiday Calendar…"; onTriggered: bar.calendar.act("addHoliday", bar.calendar.openAddHoliday) }
        Platform.MenuItem { text: "Publish Calendar…"; enabled: false; onTriggered: bar.calendar.act("publish", bar.calendar.openPublish) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Import…"; onTriggered: importer.open() }
        Platform.MenuItem { text: "Import Calendar Archive…"; onTriggered: archiveImporter.open() }
        Menu {
            title: "Export"
            Platform.MenuItem { text: bar.one ? "Export Event…" : "Export…"; onTriggered: bar.exportNow() }
            Platform.MenuItem { text: "Calendar Archive…"; onTriggered: bar.exportArchiveNow() }
        }
        Menu {
            title: "Share"
            enabled: bar.calendar.chosenEvent !== null
            Platform.MenuItem { text: "Mail"; enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("mail") }
            Platform.MenuItem { text: "Messages"; enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("messages") }
            Platform.MenuItem { text: "Notes"; enabled: bar.calendar.chosenEvent !== null; onTriggered: bar.calendar.shareChosen("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; onTriggered: bar.calendar.act("print", bar.calendar.printCurrent) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: bar.calendar.act("close", bar.calendar.close) }
    }
    Menu {
        id: editMenu
        title: "Edit"
        // In a field the words typed are undone; elsewhere the last change.
        Platform.MenuItem {
            text: bar.field === null && bar.calendar.undoLabel !== "" ? ("Undo " + bar.calendar.undoLabel) : "Undo"
            shortcut: "Ctrl+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canUndo) : bar.calendar.undone.length > 0
            onTriggered: bar.calendar.act("undo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.undo() : undefined) : bar.calendar.undo())
        }
        Platform.MenuItem {
            text: bar.field === null && bar.calendar.redoLabel !== "" ? ("Redo " + bar.calendar.redoLabel) : "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canRedo) : bar.calendar.redone.length > 0
            onTriggered: bar.calendar.act("redo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.redo() : undefined) : bar.calendar.redo())
        }
        Platform.MenuSeparator {}
        // In a field, its words; elsewhere the chosen event, put down on
        // the day clicked on.
        readonly property bool secretField: !!(bar.field && (bar.field.echoMode === TextInput.Password || bar.field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: "Cut"
            shortcut: "Ctrl+X"
            enabled: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly ? bar.field.cut() : undefined) : bar.calendar.act("cut", bar.calendar.cutEvent)
        }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: bar.field !== null ? (!editMenu.secretField && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField ? bar.field.copy() : undefined) : bar.calendar.act("copy", bar.calendar.copyEvent)
        }
        Platform.MenuItem {
            text: "Paste"
            shortcut: "Ctrl+V"
            enabled: bar.field !== null ? (!bar.field.readOnly && Boolean(bar.field.canPaste)) : (bar.calendar.clip !== null)
            onTriggered: bar.field !== null ? (!bar.field.readOnly ? bar.field.paste() : undefined) : bar.calendar.act("paste", bar.calendar.pasteEvent)
        }
        Platform.MenuItem { text: "Delete"; enabled: (bar.one || bar.calendar.chosenReminder) && bar.field === null; onTriggered: bar.calendar.deleteChosen() }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; enabled: bar.field !== null; onTriggered: bar.field.selectAll() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Duplicate"; shortcut: "Ctrl+D"; enabled: !bar.calendar.alertOpen && bar.one; onTriggered: bar.calendar.act("duplicate", bar.calendar.duplicate) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.calendar.chosenReminder ? "Edit Reminder" : "Edit Event"; shortcut: "Ctrl+E"; enabled: bar.one || bar.calendar.chosenReminder; onTriggered: bar.calendar.act("edit", bar.calendar.editEvent) }
        Platform.MenuItem {
            text: bar.calendar.chosenReminder && bar.calendar.chosenEvent?.done ? "Mark as Not Completed" : "Mark as Completed"
            shortcut: "Ctrl+Shift+C"
            enabled: bar.calendar.chosenReminder
            onTriggered: bar.calendar.act("tick", bar.calendar.toggleReminder)
        }
        Platform.MenuItem {
            text: "Get Info"
            shortcut: "Ctrl+I"
            enabled: bar.one || (bar.calendar.listChosen !== "" && bar.calendar.sidebarShown)
            onTriggered: bar.calendar.act("info", bar.calendar.showInfo)
        }
        Platform.MenuSeparator {}
        Menu {
            title: "Speech"
            Platform.MenuItem {
                text: "Start Speaking"
                enabled: bar.field !== null ? bar.field.selectedText !== "" : (bar.calendar.chosenEvent !== null)
                onTriggered: {
                    const ev = bar.calendar.chosenEvent;
                    const text = bar.field !== null ? bar.field.selectedText
                        : (ev ? [ev.title, ev.location, ev.notes].filter(s => s && String(s).trim() !== "").join(". ") : "");
                    if (text !== "") App.speak(text);
                }
            }
            Platform.MenuItem {
                text: "Stop Speaking"
                enabled: App.speaking
                onTriggered: App.stopSpeaking()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Find"; shortcut: "Ctrl+F"; onTriggered: bar.calendar.act("search", bar.calendar.search) }
    }
    Menu {
        title: "View"
        View { text: "By Day"; by: "day"; shortcut: "Ctrl+1" }
        View { text: "By Week"; by: "week"; shortcut: "Ctrl+2" }
        View { text: "By Month"; by: "month"; shortcut: "Ctrl+3" }
        View { text: "By Year"; by: "year"; shortcut: "Ctrl+4" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Next"; shortcut: "Ctrl+Right"; onTriggered: bar.calendar.act("next", () => bar.calendar.go(1)) }
        Platform.MenuItem { text: "Previous"; shortcut: "Ctrl+Left"; onTriggered: bar.calendar.act("previous", () => bar.calendar.go(-1)) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Go to Today"; shortcut: "Ctrl+T"; onTriggered: bar.calendar.act("today", bar.calendar.goToday) }
        Platform.MenuItem { text: "Go to Date…"; shortcut: "Ctrl+Shift+T"; onTriggered: bar.calendar.act("date", bar.calendar.goToDate) }
        Platform.MenuItem { text: "Refresh Calendars"; shortcut: "Ctrl+R"; onTriggered: bar.calendar.act("refreshSubs", bar.calendar.refreshSubscriptions) }
        Platform.MenuItem { text: "Time Zone…"; onTriggered: bar.calendar.act("timeZone", bar.calendar.pickTimeZone) }
        Platform.MenuItem {
            text: "Go to Next Occurrence"
            shortcut: "Ctrl+]"
            enabled: bar.calendar.chosenRepeats
            onTriggered: bar.calendar.act("nextOccurrence", () => bar.calendar.goOccurrence(1))
        }
        Platform.MenuItem {
            text: "Go to Previous Occurrence"
            shortcut: "Ctrl+["
            enabled: bar.calendar.chosenRepeats
            onTriggered: bar.calendar.act("previousOccurrence", () => bar.calendar.goOccurrence(-1))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.calendar.sidebarShown ? "Hide Calendar List" : "Show Calendar List"
            shortcut: "Meta+Ctrl+S"
            onTriggered: bar.calendar.act("sidebar", bar.calendar.toggleSidebar)
        }
        Platform.MenuItem {
            text: "Show Week Numbers"
            checkable: true
            checked: Prefs.weekNumbers
            onTriggered: Prefs.weekNumbers = !Prefs.weekNumbers
        }
        Platform.MenuItem {
            text: "Show Birthdays Calendar"
            checkable: true
            checked: Prefs.showBirthdays
            onTriggered: Prefs.showBirthdays = !Prefs.showBirthdays
        }
        Platform.MenuItem {
            text: "Show Holidays Calendar"
            checkable: true
            checked: Prefs.showHolidays
            onTriggered: Prefs.showHolidays = !Prefs.showHolidays
        }
        Platform.MenuSeparator {}
        // (While Reminders has lists.)
        Platform.MenuItem {
            visible: bar.calendar.reminderLists.length > 0
            text: "Show Completed Reminders"
            checkable: true
            checked: Prefs.doneReminders
            onTriggered: Prefs.doneReminders = !Prefs.doneReminders
        }
        Platform.MenuSeparator { visible: bar.calendar.reminderLists.length > 0 }
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem {
            text: bar.calendar.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.calendar.visibility === Window.FullScreen ? bar.calendar.showNormal() : bar.calendar.showFullScreen()
        }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.calendar.act("minimize", bar.calendar.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.calendar.toggleZoom() }
    }
}
