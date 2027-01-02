import QtCore
import QtQuick
import Qt.labs.platform as Platform
import Reminders
import "reminders.mjs" as Logic

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Notes' MenuBar.qml): a Mac's Reminders' rows, those
// with something behind them here. Ctrl is Command here; the window's own
// shortcuts take the keys (Shortcuts.qml), and its act runs each once.
Platform.MenuBar {
    id: bar

    required property var reminders
    readonly property var row: reminders.chosenRow
    // Something is chosen (`row`: the one the keys go from); how many.
    readonly property bool one: row !== null
    readonly property int count: reminders.picked.length
    readonly property var field: reminders.field

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.reminders.shellOpen = true
        onAboutToHide: bar.reminders.shellOpen = false
        title: qsTr("Reminders")
        Platform.MenuItem { text: qsTr("About Reminders"); onTriggered: About.show("Reminders", "org.ambrosia.reminders") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.reminders.act("settings", bar.reminders.showSettings) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.reminders.menusOpen += 1
        onAboutToHide: bar.reminders.menusOpen = Math.max(0, bar.reminders.menusOpen - 1)
    }
    component Tick: Platform.MenuItem {
        checkable: true
    }
    component Due: Platform.MenuItem {
        property string to
        enabled: bar.one
        onTriggered: bar.reminders.act("due-" + to, () => bar.reminders.postpone(to))
    }
    component Priority: Tick {
        property string name
        enabled: bar.one
        checked: bar.one && Logic.priorityName(bar.row.priority) === name
        onTriggered: bar.reminders.priorityPicked(name)
    }
    component Sort: Tick {
        property string by
        checked: Prefs.sortBy === by
        onTriggered: Prefs.sortBy = by
    }
    component Smart: Tick {
        property string key
        checked: Prefs.shows(key)
        onTriggered: bar.reminders.setSmart(key, !Prefs.shows(key))
    }

    Platform.FileDialog {
        id: importer
        title: qsTr("Import Reminders")
        fileMode: Platform.FileDialog.OpenFiles
        nameFilters: ["Calendar files (*.ics)", "All files (*)"]
        onAccepted: bar.reminders.importIcsFiles(files.map(file => App.readIcsFile(file)).filter(file => file && file.text))
    }
    Platform.FileDialog {
        id: exporter
        title: qsTr("Export List")
        fileMode: Platform.FileDialog.SaveFile
        nameFilters: ["Calendar files (*.ics)", "All files (*)"]
        onAccepted: bar.reminders.exportCurrentListTo(file)
    }
    function exportCurrentList() {
        const list = bar.reminders.currentList;
        if (list === null)
            return;
        const safe = String(list.name || "Reminders").replace(/[\/\\:]/g, "-");
        exporter.currentFile = StandardPaths.writableLocation(StandardPaths.DocumentsLocation) + "/" + safe + ".ics";
        exporter.open();
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Reminder"); shortcut: "Ctrl+N"; enabled: bar.reminders.canAdd; onTriggered: bar.reminders.act("new", bar.reminders.newReminder) }
        Platform.MenuItem { text: qsTr("New List"); shortcut: "Ctrl+Shift+N"; onTriggered: bar.reminders.act("newList", bar.reminders.newList) }
        Platform.MenuItem {
            text: bar.reminders.selectedTags.length > 0 ? qsTr("Create Smart List…") : qsTr("New Smart List…")
            shortcut: "Ctrl+Alt+Shift+N"
            onTriggered: bar.reminders.act("newSmartList", () => bar.reminders.selectedTags.length > 0 ? bar.reminders.newSmartListFromTags(bar.reminders.selectedTags) : bar.reminders.newSmartList())
        }
        Platform.MenuItem { text: qsTr("New Group"); onTriggered: bar.reminders.newGroup() }
        Platform.MenuItem { text: qsTr("New Section"); shortcut: "Ctrl+Alt+N"; enabled: bar.reminders.currentList !== null; onTriggered: bar.reminders.act("newSection", bar.reminders.newSection) }
        Menu {
            title: qsTr("List Type")
            enabled: bar.reminders.currentList !== null
            Tick {
                text: qsTr("Standard")
                checked: bar.reminders.currentList !== null && bar.reminders.currentList.listType !== "groceries"
                onTriggered: bar.reminders.setListType("standard")
            }
            Tick {
                text: qsTr("Groceries (Auto-Categorize)")
                checked: bar.reminders.currentList !== null && bar.reminders.currentList.listType === "groceries"
                onTriggered: bar.reminders.setListType("groceries")
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Categorize Groceries Now")
                enabled: bar.reminders.currentList !== null
                onTriggered: bar.reminders.categorizeCurrentGroceries()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Save as Template…"); enabled: bar.reminders.currentList !== null; onTriggered: bar.reminders.saveAsTemplate() }
        Platform.MenuItem { text: qsTr("View Templates…"); onTriggered: bar.reminders.showTemplates() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Import…"); onTriggered: importer.open() }
        Platform.MenuItem { text: qsTr("Export List…"); enabled: bar.reminders.currentList !== null; onTriggered: bar.exportCurrentList() }
        Menu {
            title: qsTr("Share")
            enabled: bar.one
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.one; onTriggered: bar.reminders.sharePicked("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.one; onTriggered: bar.reminders.sharePicked("messages") }
            Platform.MenuItem { text: qsTr("Notes"); enabled: bar.one; onTriggered: bar.reminders.sharePicked("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Show Info")
            shortcut: "Ctrl+I"
            enabled: bar.one || bar.reminders.currentList !== null || bar.reminders.currentCustomSmart !== null
            onTriggered: bar.reminders.act("info", bar.reminders.showInfo)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; onTriggered: bar.reminders.act("print", bar.reminders.printCurrent) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.reminders.act("close", bar.reminders.close) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        // In a field the words typed are undone; elsewhere the last change.
        Platform.MenuItem {
            text: bar.field === null && bar.reminders.undoLabel !== "" ? qsTr("Undo %1").arg(bar.reminders.undoLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canUndo) : bar.reminders.undone.length > 0
            onTriggered: bar.reminders.act("undo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.undo() : undefined) : bar.reminders.undo())
        }
        Platform.MenuItem {
            text: bar.field === null && bar.reminders.redoLabel !== "" ? qsTr("Redo %1").arg(bar.reminders.redoLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canRedo) : bar.reminders.redone.length > 0
            onTriggered: bar.reminders.act("redo", () => bar.field !== null ? (!bar.field.readOnly ? bar.field.redo() : undefined) : bar.reminders.redo())
        }
        Platform.MenuSeparator {}
        // In a field its words; elsewhere the chosen reminders, as their
        // titles, a line each.
        readonly property bool secretField: !!(bar.field && (bar.field.echoMode === TextInput.Password || bar.field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField && !bar.field.readOnly ? bar.field.cut() : undefined) : bar.reminders.act("cut", bar.reminders.cutPicked)
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: bar.field !== null ? (!editMenu.secretField && bar.field.selectedText !== "") : bar.one
            onTriggered: bar.field !== null ? (!editMenu.secretField ? bar.field.copy() : undefined) : bar.reminders.act("copy", bar.reminders.copyPicked)
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: bar.field !== null ? (!bar.field.readOnly && Boolean(bar.field.canPaste)) : bar.reminders.canAdd
            onTriggered: bar.field !== null ? (!bar.field.readOnly ? bar.field.paste() : undefined) : bar.reminders.act("paste", bar.reminders.pasteRows)
        }
        Platform.MenuItem {
            text: bar.count > 1 ? qsTr("Duplicate %1 Reminders").arg(bar.count) : qsTr("Duplicate")
            shortcut: "Ctrl+D"
            enabled: !bar.reminders.alertOpen && bar.one && bar.field === null
            onTriggered: bar.reminders.act("duplicate", bar.reminders.duplicatePicked)
        }
        Platform.MenuItem { text: qsTr("Delete"); enabled: bar.one && bar.field === null; onTriggered: bar.reminders.deleteChosen() }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: bar.field !== null || bar.reminders.rowKeys.length > 0
            onTriggered: bar.field !== null ? bar.field.selectAll() : bar.reminders.act("selectAll", bar.reminders.selectAll)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.one && bar.row.completed ? qsTr("Mark as Incomplete") : qsTr("Mark as Completed")
            shortcut: "Ctrl+Shift+C"
            enabled: bar.one
            onTriggered: bar.reminders.act("done", bar.reminders.markDone)
        }
        Menu {
            title: qsTr("Mark Due Date As")
            Due { text: qsTr("None"); to: "none"; shortcut: "Ctrl+Alt+Shift+T"; enabled: bar.one && !!bar.row.due }
            Platform.MenuSeparator {}
            Due { text: qsTr("Today"); to: "today"; shortcut: "Ctrl+T" }
            Due { text: qsTr("Tomorrow"); to: "tomorrow"; shortcut: "Ctrl+Alt+T" }
            Due { text: qsTr("This Weekend"); to: "weekend"; shortcut: "Ctrl+K" }
            Due { text: qsTr("Next Week"); to: "nextWeek"; shortcut: "Ctrl+Alt+K" }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Mark All Overdue to Today")
                shortcut: "Meta+Ctrl+T"
                enabled: bar.reminders.hasOverdue
                onTriggered: bar.reminders.act("overdue", bar.reminders.overdueToToday)
            }
        }
        Platform.MenuSeparator {}
        // A reminder under the one above it, and out from under it.
        Platform.MenuItem {
            text: bar.count > 1 ? qsTr("Indent %1 Reminders").arg(bar.count) : qsTr("Indent Reminder")
            shortcut: "Ctrl+]"
            enabled: bar.reminders.canIndent
            onTriggered: bar.reminders.act("indent", bar.reminders.indent)
        }
        Platform.MenuItem {
            text: bar.count > 1 ? qsTr("Outdent %1 Reminders").arg(bar.count) : qsTr("Outdent Reminder")
            shortcut: "Ctrl+["
            enabled: bar.reminders.canOutdent
            onTriggered: bar.reminders.act("outdent", bar.reminders.outdent)
        }
        Platform.MenuSeparator {}
        Tick {
            text: qsTr("Flag")
            shortcut: "Ctrl+Shift+F"
            enabled: bar.one
            checked: bar.one && bar.row.flagged
            onTriggered: bar.reminders.act("flag", bar.reminders.flagPicked)
        }
        Menu {
            title: qsTr("Priority")
            Priority { text: qsTr("None"); name: "none" }
            Platform.MenuSeparator {}
            Priority { text: qsTr("Low"); name: "low" }
            Priority { text: qsTr("Medium"); name: "medium" }
            Priority { text: qsTr("High"); name: "high" }
        }
        Menu {
            id: listMenu
            title: qsTr("List")
            enabled: bar.one
            Instantiator {
                model: bar.reminders.order
                delegate: Tick {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    enabled: bar.one
                    checked: bar.one && bar.count === 1 && bar.row.list === modelData.id
                    onTriggered: bar.reminders.movePicked(modelData.id)
                }
                onObjectAdded: (index, object) => listMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => listMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        // The tags there are, ticked where the chosen reminder has it.
        Menu {
            id: tagsMenu
            title: qsTr("Tags")
            Platform.MenuItem {
                text: qsTr("Add Tag…")
                shortcut: "Ctrl+Shift+T"
                enabled: bar.one
                onTriggered: bar.reminders.act("addTag", bar.reminders.addTag)
            }
            Platform.MenuSeparator { visible: bar.reminders.tags.length > 0 }
            Instantiator {
                model: bar.reminders.tags
                delegate: Tick {
                    required property string modelData
                    text: "#" + String(modelData ?? "").replace(/&/g, "&&")
                    enabled: bar.one
                    checked: bar.one && bar.row.tags.toLowerCase().split(" ").includes("#" + modelData.toLowerCase())
                    onTriggered: bar.reminders.tagPicked(modelData)
                }
                onObjectAdded: (index, object) => tagsMenu.insertItem(index + 2, object)
                onObjectRemoved: (index, object) => tagsMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Speech")
            Platform.MenuItem {
                text: qsTr("Start Speaking")
                enabled: (bar.field !== null ? bar.field.selectedText !== "" : bar.one)
                onTriggered: {
                    const text = bar.field !== null ? bar.field.selectedText : bar.reminders.textForKeys(bar.reminders.targets);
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
        Platform.MenuItem { text: qsTr("Search"); shortcut: "Ctrl+F"; onTriggered: bar.reminders.act("search", bar.reminders.search) }
    }
    Menu {
        title: qsTr("View")
        Tick {
            text: qsTr("as List")
            shortcut: "Ctrl+Alt+1"
            checked: !Prefs.columnsView
            onTriggered: bar.reminders.act("view-list", () => Prefs.columnsView = false)
        }
        Tick {
            text: qsTr("as Columns")
            shortcut: "Ctrl+Alt+2"
            checked: Prefs.columnsView
            onTriggered: bar.reminders.act("view-columns", () => Prefs.columnsView = true)
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Sort By")
            Sort { text: qsTr("Manual"); by: "manual" }
            Sort { text: qsTr("Due Date"); by: "due" }
            Sort { text: qsTr("Creation Date"); by: "created" }
            Sort { text: qsTr("Priority"); by: "priority" }
            Sort { text: qsTr("Title"); by: "title" }
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Go to Smart List")
            Tick { text: qsTr("Today"); shortcut: "Ctrl+1"; checked: bar.reminders.view === "today"; onTriggered: bar.reminders.act("go-today", () => bar.reminders.show("today")) }
            Tick { text: qsTr("Scheduled"); shortcut: "Ctrl+2"; checked: bar.reminders.view === "scheduled"; onTriggered: bar.reminders.act("go-scheduled", () => bar.reminders.show("scheduled")) }
            Tick { text: qsTr("All"); shortcut: "Ctrl+3"; checked: bar.reminders.view === "all"; onTriggered: bar.reminders.act("go-all", () => bar.reminders.show("all")) }
            Tick { text: qsTr("Flagged"); shortcut: "Ctrl+4"; checked: bar.reminders.view === "flagged"; onTriggered: bar.reminders.act("go-flagged", () => bar.reminders.show("flagged")) }
            Tick { text: qsTr("Completed"); shortcut: "Ctrl+5"; checked: bar.reminders.view === "completed"; onTriggered: bar.reminders.act("go-completed", () => bar.reminders.show("completed")) }
        }
        Menu {
            title: qsTr("Show Smart List")
            Smart { text: qsTr("Today"); key: "today" }
            Smart { text: qsTr("Scheduled"); key: "scheduled" }
            Smart { text: qsTr("All"); key: "all" }
            Smart { text: qsTr("Flagged"); key: "flagged" }
            Smart { text: qsTr("Completed"); key: "completed" }
        }
        Platform.MenuSeparator {}
        Tick { text: qsTr("Group by Time"); checked: Prefs.groupByTime; enabled: bar.reminders.view === "today"; onTriggered: Prefs.groupByTime = !Prefs.groupByTime }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: Prefs.showCompleted ? qsTr("Hide Completed") : qsTr("Show Completed")
            shortcut: "Ctrl+Shift+H"
            onTriggered: bar.reminders.act("completed", () => Prefs.showCompleted = !Prefs.showCompleted)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Show All Subtasks")
            shortcut: "Ctrl+E"
            enabled: bar.reminders.tree
            onTriggered: bar.reminders.act("unfold", () => bar.reminders.foldAll(false))
        }
        Platform.MenuItem {
            text: qsTr("Hide All Subtasks")
            shortcut: "Ctrl+Shift+E"
            enabled: bar.reminders.tree
            onTriggered: bar.reminders.act("fold", () => bar.reminders.foldAll(true))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.reminders.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar")
            shortcut: "Meta+Ctrl+S"
            onTriggered: bar.reminders.act("sidebar", bar.reminders.toggleSidebar)
        }
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem {
            text: bar.reminders.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen")
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.reminders.visibility === Window.FullScreen ? bar.reminders.showNormal() : bar.reminders.showFullScreen()
        }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.reminders.act("minimize", bar.reminders.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.reminders.toggleZoom() }
    }
}
