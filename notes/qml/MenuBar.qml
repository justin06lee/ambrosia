import QtQuick
import Qt.labs.platform as Platform
import Notes

// A window's menus (the main window's, and each note's own: `notes` is
// either), exported to Ambrosia's menu bar over DBusMenu with their
// shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the window's
// own shortcuts take the keys (Shortcuts.qml), and its act runs each once.
Platform.MenuBar {
    id: bar

    required property var notes
    readonly property var edit: notes.edit
    readonly property bool can: notes.editable

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.notes.shellOpen = true
        onAboutToHide: bar.notes.shellOpen = false
        title: "Notes"
        Platform.MenuItem { text: "About Notes"; onTriggered: About.show("Notes", "org.ambrosia.notes") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: bar.notes.act("settings", bar.notes.showSettings) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.notes.menusOpen += 1
        onAboutToHide: bar.notes.menusOpen = Math.max(0, bar.notes.menusOpen - 1)
    }
    component Kind: Platform.MenuItem {
        property string kind
        checkable: true
        checked: bar.notes.currentKind === kind
        // (A table's cell is body text.)
        enabled: bar.can && !bar.notes.inTable
        onTriggered: bar.notes.act(kind, () => bar.notes.format(kind, false))
    }

    Menu {
        title: "File"
        Platform.MenuItem { text: "New Note"; shortcut: "Ctrl+N"; onTriggered: bar.notes.act("new", bar.notes.newNote) }
        Platform.MenuItem { text: "New Folder"; shortcut: "Ctrl+Shift+N"; onTriggered: bar.notes.act("newFolder", bar.notes.newFolder) }
        Platform.MenuItem {
            text: "New Subfolder…"
            enabled: (bar.notes.folderNames ?? []).includes(bar.notes.folder ?? "") && (bar.notes.folder ?? "") !== "Notes" && (bar.notes.folder ?? "") !== ".deleted"
            onTriggered: bar.notes.newSubfolder(bar.notes.folder)
        }
        Platform.MenuItem {
            text: (bar.notes.selectedTags ?? []).length > 0 ? "Create Smart Folder…" : "New Smart Folder…"
            shortcut: "Ctrl+Alt+N"
            onTriggered: bar.notes.act("newSmartFolder", () => (bar.notes.selectedTags ?? []).length > 0 ? bar.notes.newSmartFolderFromTags(bar.notes.selectedTags) : bar.notes.newSmartFolder())
        }
        Platform.MenuItem {
            text: "Edit Smart Folder…"
            visible: String(bar.notes.folder ?? "").startsWith("smart:")
            onTriggered: bar.notes.editSmartFolder(String(bar.notes.folder).slice(6))
        }
        Platform.MenuItem {
            text: "Rename Folder…"
            enabled: (bar.notes.folderNames ?? []).includes(bar.notes.folder ?? "")
            onTriggered: bar.notes.act("renameFolder", bar.notes.askRenameFolder)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: bar.notes.act("close", bar.notes.close) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.notes.open?.pinned ? "Unpin Note" : "Pin Note"
            enabled: bar.notes.open !== null && !bar.notes.inDeleted
            onTriggered: bar.notes.togglePin(bar.notes.chosen)
        }
        Platform.MenuItem {
            text: "Duplicate Note"
            shortcut: "Ctrl+D"
            enabled: !bar.notes.alertOpen && bar.notes.open !== null && !bar.notes.inDeleted && !bar.notes.isChosenLocked
            onTriggered: bar.notes.act("duplicate", () => bar.notes.duplicateNote(bar.notes.chosen))
        }
        Platform.MenuItem {
            text: bar.notes.isChosenLocked ? "Remove Lock…" : "Lock Note…"
            enabled: bar.notes.open !== null && !bar.notes.inDeleted
            onTriggered: bar.notes.isChosenLocked ? bar.notes.removeLock(bar.notes.chosen) : bar.notes.lockNote(bar.notes.chosen)
        }
        Platform.MenuItem {
            text: "Close All Locked Notes"
            shortcut: "Ctrl+Alt+L"
            enabled: bar.notes.hasUnlockedLockedNotes
            onTriggered: bar.notes.act("closeLocked", bar.notes.closeAllLockedNotes)
        }
        Platform.MenuItem { text: "Recover Note"; enabled: bar.notes.open !== null && bar.notes.inDeleted; onTriggered: bar.notes.recover(bar.notes.chosen) }
        Platform.MenuItem {
            text: bar.notes.inDeleted ? "Delete Note Permanently…" : "Delete Note"
            enabled: bar.notes.open !== null
            onTriggered: bar.notes.deleteNote(bar.notes.chosen)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Import to Notes…"; onTriggered: bar.notes.importNotes() }
        Platform.MenuItem { text: "Export as Markdown…"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.exportMarkdown() }
        Platform.MenuItem { text: "Export as PDF…"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.exportPdf() }
        Menu {
            title: "Share"
            enabled: bar.notes.open !== null && !bar.notes.isChosenLocked
            Platform.MenuItem { text: "Mail"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.shareNote("mail") }
            Platform.MenuItem { text: "Messages"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.shareNote("messages") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.act("print", bar.notes.printOut) }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: {
            const f = bar.notes.activeFocusItem;
            return (f && f !== bar.edit && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
        }
        readonly property bool secretField: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        readonly property bool editHasUndo: bar.can && (bar.edit?.canUndo ?? false)
        readonly property bool editHasRedo: bar.can && (bar.edit?.canRedo ?? false)
        readonly property bool preferNoteUndo: !bar.notes.sketchOpen && editMenu.field === null && !(bar.edit?.activeFocus && editHasUndo) && Boolean(bar.notes.canUndoNoteAction)
        readonly property bool preferNoteRedo: !bar.notes.sketchOpen && editMenu.field === null && !(bar.edit?.activeFocus && editHasRedo) && Boolean(bar.notes.canRedoNoteAction)
        Platform.MenuItem {
            text: editMenu.preferNoteUndo && bar.notes.undoNoteActionLabel !== "" ? ("Undo " + bar.notes.undoNoteActionLabel) : "Undo"
            shortcut: "Ctrl+Z"
            enabled: bar.notes.sketchOpen
                ? bar.notes.canUndoSketch
                : (editMenu.field !== null
                    ? (!editMenu.field.readOnly && Boolean(editMenu.field.canUndo))
                    : (editMenu.preferNoteUndo || editMenu.editHasUndo))
            onTriggered: {
                if (bar.notes.sketchOpen) {
                    bar.notes.act("undoSketch", bar.notes.undoSketchStroke);
                } else if (editMenu.field !== null) {
                    if (!editMenu.field.readOnly && editMenu.field.canUndo) editMenu.field.undo();
                } else if (editMenu.preferNoteUndo) {
                    bar.notes.act("undoNote", bar.notes.undoNoteAction);
                } else if (bar.edit) {
                    bar.edit.undo();
                }
            }
        }
        Platform.MenuItem {
            text: editMenu.preferNoteRedo && bar.notes.redoNoteActionLabel !== "" ? ("Redo " + bar.notes.redoNoteActionLabel) : "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: !bar.notes.sketchOpen
                && (editMenu.field !== null
                    ? (!editMenu.field.readOnly && Boolean(editMenu.field.canRedo))
                    : (editMenu.preferNoteRedo || editMenu.editHasRedo))
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.field.readOnly && editMenu.field.canRedo) editMenu.field.redo();
                } else if (editMenu.preferNoteRedo) {
                    bar.notes.act("redoNote", bar.notes.redoNoteAction);
                } else if (bar.edit) {
                    bar.edit.redo();
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Cut"
            shortcut: "Ctrl+X"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.secretField && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0) : (bar.can && (bar.edit?.selectedText ?? "") !== ""))
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField && !editMenu.field.readOnly) editMenu.field.cut(); } else bar.notes.clip("cut"); }
        }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.secretField && String(editMenu.field.selectedText || "").length > 0) : ((bar.edit?.selectedText ?? "") !== ""))
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField) editMenu.field.copy(); } else bar.notes.clip("copy"); }
        }
        Platform.MenuItem {
            text: "Paste"
            shortcut: "Ctrl+V"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : bar.can)
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly) editMenu.field.paste(); } else bar.notes.clip("paste"); }
        }
        Platform.MenuItem { text: "Paste and Match Style"; shortcut: "Ctrl+Alt+Shift+V"; enabled: !bar.notes.sketchOpen && editMenu.field === null && bar.can; onTriggered: bar.notes.act("pastePlain", () => bar.notes.clip("pastePlain")) }
        Platform.MenuItem {
            text: "Select All"
            shortcut: "Ctrl+A"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? String(editMenu.field.text || "").length > 0 : (bar.notes.open !== null))
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.edit.selectAll()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Attach File…"; shortcut: "Ctrl+Shift+A"; enabled: bar.can; onTriggered: bar.notes.act("attach", bar.notes.attach) }
        Platform.MenuItem { text: "Insert Sketch…"; enabled: bar.can; onTriggered: bar.notes.act("sketch", bar.notes.toggleSketch) }
        Platform.MenuItem { text: bar.notes.currentLink !== "" ? "Edit Link…" : "Add Link…"; shortcut: "Ctrl+K"; enabled: bar.can; onTriggered: bar.notes.act("link", bar.notes.addLink) }
        Platform.MenuSeparator {}
        Menu {
            title: "Find"
            Platform.MenuItem { text: "Note List Search…"; shortcut: "Ctrl+Alt+F"; onTriggered: bar.notes.act("search", bar.notes.search) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Find…"; shortcut: "Ctrl+F"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("find", () => bar.notes.find(false)) }
            Platform.MenuItem { text: "Find and Replace…"; shortcut: "Ctrl+Shift+F"; enabled: bar.can; onTriggered: bar.notes.act("replace", () => bar.notes.find(true)) }
            Platform.MenuItem { text: "Find Next"; shortcut: "Ctrl+G"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("findNext", () => bar.notes.findNext(1)) }
            Platform.MenuItem { text: "Find Previous"; shortcut: "Ctrl+Shift+G"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("findPrevious", () => bar.notes.findNext(-1)) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Use Selection for Find"; shortcut: "Ctrl+E"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.notes.act("findSelection", bar.notes.findSelection) }
            Platform.MenuItem { text: "Jump to Selection"; shortcut: "Ctrl+J"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("jump", bar.notes.jump) }
        }
        Menu {
            title: "Spelling and Grammar"
            Platform.MenuItem { text: "Show Spelling and Grammar"; shortcut: "Ctrl+Shift+;"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("showSpelling", bar.notes.showSpelling) }
            Platform.MenuItem { text: "Check Document Now"; shortcut: "Ctrl+;"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("checkSpelling", bar.notes.checkSpelling) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Check Spelling While Typing"; checkable: true; checked: Prefs.spelling; onTriggered: Prefs.spelling = !Prefs.spelling }
            Platform.MenuItem { text: "Correct Spelling Automatically"; checkable: true; checked: Prefs.autoCorrect; onTriggered: Prefs.autoCorrect = !Prefs.autoCorrect }
        }
        Menu {
            title: "Substitutions"
            Platform.MenuItem { text: "Show Substitutions"; enabled: bar.notes.open !== null; onTriggered: bar.notes.showSubstitutions() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Smart Quotes"; checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
            Platform.MenuItem { text: "Smart Dashes"; checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
            Platform.MenuItem { text: "Smart Links"; checkable: true; checked: Prefs.smartLinks; onTriggered: Prefs.smartLinks = !Prefs.smartLinks }
            Platform.MenuItem { text: "Data Detectors"; checkable: true; checked: Prefs.dataDetectors; onTriggered: Prefs.dataDetectors = !Prefs.dataDetectors }
            Platform.MenuItem { text: "Text Replacement"; checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
        }
        Menu {
            title: "Transformations"
            Platform.MenuItem { text: "Make Upper Case"; enabled: bar.can; onTriggered: bar.notes.changeCase("upper") }
            Platform.MenuItem { text: "Make Lower Case"; enabled: bar.can; onTriggered: bar.notes.changeCase("lower") }
            Platform.MenuItem { text: "Capitalize"; enabled: bar.can; onTriggered: bar.notes.changeCase("capitalize") }
        }
        Menu {
            title: "Speech"
            Platform.MenuItem { text: "Start Speaking"; enabled: bar.notes.open !== null; onTriggered: bar.notes.startSpeaking() }
            Platform.MenuItem { text: "Stop Speaking"; enabled: App.speaking; onTriggered: bar.notes.stopSpeaking() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Insert Date and Time"; enabled: bar.can; onTriggered: bar.notes.insertDateTime() }
    }
    Menu {
        title: "Format"
        Kind { text: "Title"; kind: "title"; shortcut: "Ctrl+Shift+T" }
        Kind { text: "Heading"; kind: "heading"; shortcut: "Ctrl+Shift+H" }
        Kind { text: "Subheading"; kind: "subheading"; shortcut: "Ctrl+Shift+J" }
        Kind { text: "Body"; kind: "body"; shortcut: "Ctrl+Shift+B" }
        Kind { text: "Monostyled"; kind: "mono"; shortcut: "Ctrl+Shift+M" }
        Kind { text: "Bulleted List"; kind: "bullet"; shortcut: "Ctrl+Shift+7" }
        Kind { text: "Dashed List"; kind: "dash"; shortcut: "Ctrl+Shift+8" }
        Kind { text: "Numbered List"; kind: "number"; shortcut: "Ctrl+Shift+9" }
        Platform.MenuSeparator {}
        Kind { text: "Checklist"; kind: "check"; shortcut: "Ctrl+Shift+L" }
        Platform.MenuItem {
            text: bar.notes.currentChecked ? "Mark as Unchecked" : "Mark as Checked"
            shortcut: "Ctrl+Shift+U"
            enabled: bar.can && bar.notes.currentKind === "check"
            onTriggered: bar.notes.act("checked", () => bar.notes.format("checked", false))
        }
        Menu {
            title: "More"
            enabled: bar.can
            Platform.MenuItem { text: "Move Checked to Bottom"; enabled: bar.can; onTriggered: bar.notes.format("moveChecked", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Check All"; enabled: bar.can; onTriggered: bar.notes.format("checkAll", false) }
            Platform.MenuItem { text: "Uncheck All"; enabled: bar.can; onTriggered: bar.notes.format("uncheckAll", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Delete Checked"; enabled: bar.can; onTriggered: bar.notes.format("deleteChecked", false) }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Block Quote"
            shortcut: "Ctrl+'"
            checkable: true
            checked: bar.notes.currentQuote
            enabled: bar.can
            onTriggered: bar.notes.act("quote", () => bar.notes.format("quote", false))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Table"; shortcut: "Ctrl+Alt+T"; enabled: bar.can && !bar.notes.inTable; onTriggered: bar.notes.act("table", () => bar.notes.table("insert")) }
        Platform.MenuItem { text: "Convert to Text"; enabled: bar.can && bar.notes.inTable; onTriggered: bar.notes.table("text") }
        Platform.MenuSeparator {}
        Menu {
            title: "Font"
            Platform.MenuItem { text: "Bold"; shortcut: "Ctrl+B"; enabled: bar.can; onTriggered: bar.notes.act("bold", () => bar.notes.format("bold", false)) }
            Platform.MenuItem { text: "Italic"; shortcut: "Ctrl+I"; enabled: bar.can; onTriggered: bar.notes.act("italic", () => bar.notes.format("italic", false)) }
            Platform.MenuItem { text: "Underline"; shortcut: "Ctrl+U"; enabled: bar.can; onTriggered: bar.notes.act("underline", () => bar.notes.format("underline", false)) }
            Platform.MenuItem { text: "Strikethrough"; enabled: bar.can; onTriggered: bar.notes.format("strike", false) }
        }
        Menu {
            title: "Highlight"
            enabled: bar.can
            Platform.MenuItem { text: "Purple"; shortcut: "Ctrl+Shift+E"; enabled: bar.can; onTriggered: bar.notes.act("highlightPurple", () => bar.notes.format("highlight:purple", false)) }
            Platform.MenuItem { text: "Pink"; enabled: bar.can; onTriggered: bar.notes.format("highlight:pink", false) }
            Platform.MenuItem { text: "Orange"; enabled: bar.can; onTriggered: bar.notes.format("highlight:orange", false) }
            Platform.MenuItem { text: "Mint"; enabled: bar.can; onTriggered: bar.notes.format("highlight:mint", false) }
            Platform.MenuItem { text: "Blue"; enabled: bar.can; onTriggered: bar.notes.format("highlight:blue", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Remove Highlight"; enabled: bar.can; onTriggered: bar.notes.format("highlight:", false) }
        }
        Menu {
            title: "Indentation"
            Platform.MenuItem { text: "Increase"; shortcut: "Ctrl+]"; enabled: bar.can; onTriggered: bar.notes.act("in", () => bar.notes.format("in", false)) }
            Platform.MenuItem { text: "Decrease"; shortcut: "Ctrl+["; enabled: bar.can; onTriggered: bar.notes.act("out", () => bar.notes.format("out", false)) }
        }
        Platform.MenuSeparator {}
        Menu {
            title: "Math Results"
            Platform.MenuItem { text: "Insert Results"; checkable: true; checked: Prefs.mathResults === "insert"; onTriggered: Prefs.mathResults = "insert" }
            Platform.MenuItem { text: "Suggest Results"; checkable: true; checked: Prefs.mathResults === "suggest"; onTriggered: Prefs.mathResults = "suggest" }
            Platform.MenuItem { text: "Off"; checkable: true; checked: Prefs.mathResults === "off"; onTriggered: Prefs.mathResults = "off" }
        }
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: "as List"; shortcut: "Ctrl+1"; checkable: true; checked: bar.notes.viewMode === "list"; onTriggered: bar.notes.act("viewList", () => bar.notes.setViewMode("list")) }
        Platform.MenuItem { text: "as Gallery"; shortcut: "Ctrl+2"; checkable: true; checked: bar.notes.viewMode === "gallery"; onTriggered: bar.notes.act("viewGallery", () => bar.notes.setViewMode("gallery")) }
        Platform.MenuItem { text: bar.notes.viewMode === "attachments" ? "Hide Attachments Browser" : "Show Attachments Browser"; shortcut: "Ctrl+3"; checkable: true; checked: bar.notes.viewMode === "attachments"; onTriggered: bar.notes.act("viewAttachments", () => bar.notes.setViewMode(bar.notes.viewMode === "attachments" ? "list" : "attachments")) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.notes.sidebarShown ? "Hide Folders" : "Show Folders"; shortcut: "Ctrl+Alt+S"; onTriggered: bar.notes.act("folders", bar.notes.toggleFolders) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Sort by Date Edited"; checkable: true; checked: Prefs.sortBy === "edited"; onTriggered: Prefs.sortBy = "edited" }
        Platform.MenuItem { text: "Sort by Date Created"; checkable: true; checked: Prefs.sortBy === "created"; onTriggered: Prefs.sortBy = "created" }
        Platform.MenuItem { text: "Sort by Title"; checkable: true; checked: Prefs.sortBy === "title"; onTriggered: Prefs.sortBy = "title" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Group Notes by Date"; checkable: true; checked: Prefs.grouped; enabled: Prefs.sortBy !== "title"; onTriggered: Prefs.grouped = !Prefs.grouped }
        Platform.MenuItem { text: "Show Word Count"; checkable: true; checked: Prefs.showWordCount; onTriggered: Prefs.showWordCount = !Prefs.showWordCount }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.notes.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.notes.visibility === Window.FullScreen ? bar.notes.showNormal() : bar.notes.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.notes.act("minimize", bar.notes.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.notes.toggleZoom() }
        Platform.MenuSeparator {}
        // The main window back, once it was closed with notes in windows
        // of their own (while it is up, the menu bar lists it below).
        Platform.MenuItem { text: "Notes"; shortcut: "Ctrl+0"; visible: !bar.notes.mainShown; onTriggered: bar.notes.act("main", bar.notes.showMain) }
        Platform.MenuItem { text: "Open Note in New Window"; enabled: bar.notes.canWindow; onTriggered: bar.notes.openWindow(bar.notes.chosen) }
    }
}
