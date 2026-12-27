import QtQuick
import Reminders

// The window's keys. Ctrl is Command here (the session's keyboard); each
// is also a menu item's shortcut, so the window runs it once (act). While
// a field has the keys, the keys a field knows (Undo, Copy) are its own.
Item {
    id: keys

    required property var window
    readonly property bool inField: {
        const f = window ? window.activeFocusItem : null;
        return !!(f && typeof f.copy === "function" && typeof f.selectAll === "function");
    }

    component Key: Shortcut {
        property string name
        property var run
        property bool allow: true
        enabled: allow && !(keys.window && keys.window.alertOpen)
        onActivated: keys.window.act(name, run)
        onActivatedAmbiguously: keys.window.act(name, run)
    }
    Key { sequences: ["Ctrl+N", "Meta+N"]; name: "new"; run: () => keys.window.newReminder() }
    Key { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; name: "newList"; run: () => keys.window.newList() }
    Key { sequences: ["Ctrl+Alt+Shift+N", "Meta+Alt+Shift+N"]; name: "newSmartList"; run: () => keys.window.selectedTags.length > 0 ? keys.window.newSmartListFromTags(keys.window.selectedTags) : keys.window.newSmartList() }
    Key { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; name: "newSection"; run: () => keys.window.newSection() }
    Key { sequences: ["Ctrl+I", "Meta+I"]; name: "info"; run: () => keys.window.showInfo() }
    Key { sequences: ["Ctrl+P", "Meta+P"]; name: "print"; run: () => keys.window.printCurrent() }
    Key { sequences: ["Ctrl+W", "Meta+W"]; name: "close"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+M", "Meta+M"]; name: "minimize"; run: () => keys.window.showMinimized() }
    Key { sequences: ["Ctrl+Q", "Meta+Q"]; name: "quit"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+,", "Meta+,"]; name: "settings"; run: () => keys.window.showSettings() }
    Key { sequences: ["Ctrl+Z", "Meta+Z"]; allow: !keys.inField; name: "undo"; run: () => keys.window.undo() }
    Key { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; allow: !keys.inField; name: "redo"; run: () => keys.window.redo() }
    // (In a field these four are the field's: it takes them first.)
    Key { sequences: ["Ctrl+X", "Meta+X"]; allow: !keys.inField; name: "cut"; run: () => keys.window.cutPicked() }
    Key { sequences: ["Ctrl+C", "Meta+C"]; allow: !keys.inField; name: "copy"; run: () => keys.window.copyPicked() }
    Key { sequences: ["Ctrl+V", "Meta+V"]; allow: !keys.inField; name: "paste"; run: () => keys.window.pasteRows() }
    Key { sequences: ["Ctrl+D", "Meta+D"]; allow: !keys.inField; name: "duplicate"; run: () => keys.window.duplicatePicked() }
    Key { sequences: ["Ctrl+A", "Meta+A"]; allow: !keys.inField; name: "selectAll"; run: () => keys.window.selectAll() }
    Key { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; name: "done"; run: () => keys.window.markDone() }
    Key { sequences: ["Ctrl+]", "Meta+]"]; name: "indent"; run: () => keys.window.indent() }
    Key { sequences: ["Ctrl+[", "Meta+["]; name: "outdent"; run: () => keys.window.outdent() }
    Key { sequences: ["Ctrl+Shift+T", "Meta+Shift+T"]; name: "addTag"; run: () => keys.window.addTag() }
    Key { sequences: ["Ctrl+E", "Meta+E"]; name: "unfold"; run: () => keys.window.foldAll(false) }
    Key { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; name: "fold"; run: () => keys.window.foldAll(true) }
    Key { sequences: ["Ctrl+Alt+Shift+T", "Meta+Alt+Shift+T"]; name: "due-none"; run: () => keys.window.postpone("none") }
    Key { sequences: ["Ctrl+T", "Meta+T"]; name: "due-today"; run: () => keys.window.postpone("today") }
    Key { sequences: ["Ctrl+Alt+T", "Meta+Alt+T"]; name: "due-tomorrow"; run: () => keys.window.postpone("tomorrow") }
    Key { sequences: ["Ctrl+K", "Meta+K"]; name: "due-weekend"; run: () => keys.window.postpone("weekend") }
    Key { sequences: ["Ctrl+Alt+K", "Meta+Alt+K"]; name: "due-nextWeek"; run: () => keys.window.postpone("nextWeek") }
    Key { sequences: ["Meta+Ctrl+T"]; enabled: keys.window.hasOverdue; name: "overdue"; run: () => keys.window.overdueToToday() }
    Key { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; name: "flag"; run: () => keys.window.flagPicked() }
    Key { sequences: ["Ctrl+F", "Meta+F"]; name: "search"; run: () => keys.window.search() }
    Key { sequences: ["Ctrl+Shift+H", "Meta+Shift+H"]; name: "completed"; run: () => Prefs.showCompleted = !Prefs.showCompleted }
    Key { sequences: ["Ctrl+1", "Meta+1"]; name: "go-today"; run: () => keys.window.show("today") }
    Key { sequences: ["Ctrl+2", "Meta+2"]; name: "go-scheduled"; run: () => keys.window.show("scheduled") }
    Key { sequences: ["Ctrl+3", "Meta+3"]; name: "go-all"; run: () => keys.window.show("all") }
    Key { sequences: ["Ctrl+4", "Meta+4"]; name: "go-flagged"; run: () => keys.window.show("flagged") }
    Key { sequences: ["Ctrl+5", "Meta+5"]; name: "go-completed"; run: () => keys.window.show("completed") }
    Key { sequences: ["Ctrl+Alt+1", "Meta+Alt+1"]; name: "view-list"; run: () => Prefs.columnsView = false }
    Key { sequences: ["Ctrl+Alt+2", "Meta+Alt+2"]; name: "view-columns"; run: () => Prefs.columnsView = true }
    Key { sequences: ["Meta+Ctrl+S", "Ctrl+Alt+S", "Meta+Alt+S"]; name: "sidebar"; run: () => keys.window.toggleSidebar() }
}
