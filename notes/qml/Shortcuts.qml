import QtQuick
import Notes

// The keys of a Notes window, the main one's and a note's own alike. Ctrl
// is Command here (the session's keyboard); each is also a menu item's
// shortcut, so the window runs it once (Editing.act).
Item {
    id: keys

    required property var window

    component Key: Shortcut {
        property string name
        property var run
        property bool allow: true
        enabled: allow && !(keys.window && keys.window.alertOpen)
        onActivated: keys.window.act(name, run)
        onActivatedAmbiguously: keys.window.act(name, run)
    }
    Key {
        sequences: ["Ctrl+Z", "Meta+Z"]
        name: "undoNote"
        allow: Boolean(keys.window && !keys.window.sketchOpen && keys.window.canUndoNoteAction
            && !(keys.window.edit && keys.window.edit.activeFocus && keys.window.edit.canUndo)
            && !(keys.window.activeFocusItem && keys.window.activeFocusItem !== keys.window.edit && typeof keys.window.activeFocusItem.undo === "function"))
        run: () => keys.window.undoNoteAction()
    }
    Key {
        sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]
        name: "redoNote"
        allow: Boolean(keys.window && !keys.window.sketchOpen && keys.window.canRedoNoteAction
            && !(keys.window.edit && keys.window.edit.activeFocus && keys.window.edit.canRedo)
            && !(keys.window.activeFocusItem && keys.window.activeFocusItem !== keys.window.edit && typeof keys.window.activeFocusItem.redo === "function"))
        run: () => keys.window.redoNoteAction()
    }
    Key { sequences: ["Ctrl+N", "Meta+N"]; name: "new"; run: () => keys.window.newNote() }
    Key { sequences: ["Ctrl+D", "Meta+D"]; name: "duplicate"; run: () => keys.window.duplicateNote(keys.window.chosen) }
    Key { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; name: "newFolder"; run: () => keys.window.newFolder() }
    Key { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; name: "newSmartFolder"; run: () => keys.window.newSmartFolder() }
    Key { sequences: ["Ctrl+W", "Meta+W"]; name: "close"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+P", "Meta+P"]; name: "print"; run: () => keys.window.printOut() }
    Key { sequences: ["Ctrl+M", "Meta+M"]; name: "minimize"; run: () => keys.window.showMinimized() }
    Key { sequences: ["Ctrl+Q", "Meta+Q"]; name: "quit"; run: () => keys.window.quit() }
    Key { sequences: ["Ctrl+,", "Meta+,"]; name: "settings"; run: () => keys.window.showSettings() }
    Key { sequences: ["Ctrl+Alt+F", "Meta+Alt+F"]; name: "search"; run: () => keys.window.search() }
    Key { sequences: ["Ctrl+Alt+L", "Meta+Alt+L"]; name: "closeLocked"; run: () => keys.window.closeAllLockedNotes() }
    Key { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; name: "folders"; run: () => keys.window.toggleFolders() }
    Key { sequences: ["Ctrl+1", "Meta+1"]; name: "viewList"; run: () => keys.window.setViewMode("list") }
    Key { sequences: ["Ctrl+2", "Meta+2"]; name: "viewGallery"; run: () => keys.window.setViewMode("gallery") }
    Key { sequences: ["Ctrl+3", "Meta+3"]; name: "viewAttachments"; run: () => keys.window.setViewMode(keys.window.viewMode === "attachments" ? "list" : "attachments") }
    Key { sequences: ["Ctrl+F", "Meta+F"]; name: "find"; run: () => keys.window.find(false) }
    Key { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; name: "replace"; run: () => keys.window.find(true) }
    Key { sequences: ["Ctrl+G", "Meta+G"]; name: "findNext"; run: () => keys.window.findNext(1) }
    Key { sequences: ["Ctrl+Shift+G", "Meta+Shift+G"]; name: "findPrevious"; run: () => keys.window.findNext(-1) }
    Key { sequences: ["Ctrl+E", "Meta+E"]; name: "findSelection"; run: () => keys.window.findSelection() }
    Key { sequences: ["Ctrl+J", "Meta+J"]; name: "jump"; run: () => keys.window.jump() }
    Key { sequences: ["Ctrl+;", "Meta+;"]; name: "checkSpelling"; run: () => keys.window.checkSpelling() }
    Key { sequences: ["Ctrl+Shift+;", "Ctrl+:", "Meta+Shift+;", "Meta+:"]; name: "showSpelling"; run: () => keys.window.showSpelling() }
    Key { sequences: ["Ctrl+K", "Meta+K"]; name: "link"; run: () => keys.window.addLink() }
    Key { sequences: ["Ctrl+Shift+A", "Meta+Shift+A"]; name: "attach"; run: () => keys.window.attach() }
    Key { sequences: ["Ctrl+Alt+Shift+V", "Meta+Alt+Shift+V"]; name: "pastePlain"; run: () => keys.window.clip("pastePlain") }
    Key { sequences: ["Ctrl+Shift+T", "Meta+Shift+T"]; name: "title"; run: () => keys.window.format("title", false) }
    Key { sequences: ["Ctrl+Shift+H", "Meta+Shift+H"]; name: "heading"; run: () => keys.window.format("heading", false) }
    Key { sequences: ["Ctrl+Shift+J", "Meta+Shift+J"]; name: "subheading"; run: () => keys.window.format("subheading", false) }
    Key { sequences: ["Ctrl+Shift+B", "Meta+Shift+B"]; name: "body"; run: () => keys.window.format("body", false) }
    Key { sequences: ["Ctrl+Shift+M", "Meta+Shift+M"]; name: "mono"; run: () => keys.window.format("mono", false) }
    Key { sequences: ["Ctrl+Shift+7", "Ctrl+&", "Meta+Shift+7", "Meta+&"]; name: "bullet"; run: () => keys.window.format("bullet", false) }
    Key { sequences: ["Ctrl+Shift+8", "Ctrl+*", "Meta+Shift+8", "Meta+*"]; name: "dash"; run: () => keys.window.format("dash", false) }
    Key { sequences: ["Ctrl+Shift+9", "Ctrl+(", "Meta+Shift+9", "Meta+("]; name: "number"; run: () => keys.window.format("number", false) }
    Key { sequences: ["Ctrl+Shift+L", "Meta+Shift+L"]; name: "check"; run: () => keys.window.format("check", false) }
    Key { sequences: ["Ctrl+Shift+U", "Meta+Shift+U"]; name: "checked"; run: () => keys.window.format("checked", false) }
    Key { sequences: ["Ctrl+'", "Meta+'"]; name: "quote"; run: () => keys.window.format("quote", false) }
    Key { sequences: ["Ctrl+B", "Meta+B"]; name: "bold"; run: () => keys.window.format("bold", false) }
    Key { sequences: ["Ctrl+I", "Meta+I"]; name: "italic"; run: () => keys.window.format("italic", false) }
    Key { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; name: "highlightPurple"; run: () => keys.window.format("highlight:purple", false) }
    Key { sequences: ["Ctrl+U", "Meta+U"]; name: "underline"; run: () => keys.window.format("underline", false) }
    // (⌘] and ⌘[ come from the session's keyboard as Forward and Back.)
    Key { sequences: ["Ctrl+]", "Meta+]", "Alt+Right"]; name: "in"; run: () => keys.window.format("in", false) }
    Key { sequences: ["Ctrl+[", "Meta+[", "Alt+Left"]; name: "out"; run: () => keys.window.format("out", false) }
    Key { sequences: ["Ctrl+0", "Meta+0"]; name: "main"; run: () => keys.window.showMain() }
    // A table, and in one a row over or under the cursor's, a column
    // before or after it (a Mac's ⌥⌘T and ⌥⌘ with the arrows).
    Key { sequences: ["Ctrl+Alt+T", "Meta+Alt+T"]; name: "table"; run: () => keys.window.table("insert") }
    Key { sequences: ["Ctrl+Alt+Up", "Meta+Alt+Up"]; name: "rowAbove"; run: () => keys.window.table("rowAbove") }
    Key { sequences: ["Ctrl+Alt+Down", "Meta+Alt+Down"]; name: "rowBelow"; run: () => keys.window.table("rowBelow") }
    Key { sequences: ["Ctrl+Alt+Left", "Meta+Alt+Left"]; name: "columnBefore"; run: () => keys.window.table("columnBefore") }
    Key { sequences: ["Ctrl+Alt+Right", "Meta+Alt+Right"]; name: "columnAfter"; run: () => keys.window.table("columnAfter") }
}
