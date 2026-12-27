import QtQuick
import Calendar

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
    Key { sequences: ["Ctrl+N", "Meta+N"]; name: "new"; run: () => keys.window.newEvent() }
    Key { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; name: "newReminder"; run: () => keys.window.newReminder() }
    Key { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; name: "newCalendar"; run: () => keys.window.newCalendar() }
    Key { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; name: "subscribe"; run: () => keys.window.newSubscription() }
    Key { sequences: ["Ctrl+I", "Meta+I"]; name: "info"; run: () => keys.window.showInfo() }
    Key { sequences: ["Ctrl+E", "Meta+E"]; name: "edit"; run: () => keys.window.editEvent() }
    Key { sequences: ["Ctrl+D", "Meta+D"]; name: "duplicate"; run: () => keys.window.duplicate() }
    // (With no field in use: the chosen event's.)
    Key { sequences: ["Ctrl+X", "Meta+X"]; allow: !keys.inField; name: "cut"; run: () => keys.window.cutEvent() }
    Key { sequences: ["Ctrl+C", "Meta+C"]; allow: !keys.inField; name: "copy"; run: () => keys.window.copyEvent() }
    Key { sequences: ["Ctrl+V", "Meta+V"]; allow: !keys.inField; name: "paste"; run: () => keys.window.pasteEvent() }
    Key { sequences: ["Ctrl+P", "Meta+P"]; name: "print"; run: () => keys.window.printCurrent() }
    Key { sequences: ["Ctrl+W", "Meta+W"]; name: "close"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+M", "Meta+M"]; name: "minimize"; run: () => keys.window.showMinimized() }
    Key { sequences: ["Ctrl+Q", "Meta+Q"]; name: "quit"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+,", "Meta+,"]; name: "settings"; run: () => keys.window.showSettings() }
    Key { sequences: ["Ctrl+Z", "Meta+Z"]; allow: !keys.inField; name: "undo"; run: () => keys.window.undo() }
    Key { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; allow: !keys.inField; name: "redo"; run: () => keys.window.redo() }
    Key { sequences: ["Ctrl+1", "Meta+1"]; name: "day"; run: () => keys.window.show("day") }
    Key { sequences: ["Ctrl+2", "Meta+2"]; name: "week"; run: () => keys.window.show("week") }
    Key { sequences: ["Ctrl+3", "Meta+3"]; name: "month"; run: () => keys.window.show("month") }
    Key { sequences: ["Ctrl+4", "Meta+4"]; name: "year"; run: () => keys.window.show("year") }
    Key { sequences: ["Ctrl+Right", "Meta+Right"]; name: "next"; run: () => keys.window.go(1) }
    Key { sequences: ["Ctrl+Left", "Meta+Left"]; name: "previous"; run: () => keys.window.go(-1) }
    Key { sequences: ["Ctrl+T", "Meta+T"]; name: "today"; run: () => keys.window.goToday() }
    Key { sequences: ["Ctrl+Shift+T", "Meta+Shift+T"]; name: "date"; run: () => keys.window.goToDate() }
    Key { sequences: ["Ctrl+R", "Meta+R"]; name: "refreshSubs"; run: () => keys.window.refreshSubscriptions() }
    Key { sequences: ["Ctrl+F", "Meta+F"]; name: "search"; run: () => keys.window.search() }
    Key { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; name: "tick"; run: () => keys.window.toggleReminder() }
    Key { sequences: ["Ctrl+]", "Meta+]"]; name: "nextOccurrence"; run: () => keys.window.goOccurrence(1) }
    Key { sequences: ["Ctrl+[", "Meta+["]; name: "previousOccurrence"; run: () => keys.window.goOccurrence(-1) }
    Key { sequences: ["Meta+Ctrl+S"]; name: "sidebar"; run: () => keys.window.toggleSidebar() }
}
