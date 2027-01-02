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
        title: qsTr("Notes")
        Platform.MenuItem { text: qsTr("About Notes"); onTriggered: About.show("Notes", "org.ambrosia.notes") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.notes.act("settings", bar.notes.showSettings) }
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
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Note"); shortcut: "Ctrl+N"; onTriggered: bar.notes.act("new", bar.notes.newNote) }
        Platform.MenuItem { text: qsTr("New Folder"); shortcut: "Ctrl+Shift+N"; onTriggered: bar.notes.act("newFolder", bar.notes.newFolder) }
        Platform.MenuItem {
            text: qsTr("New Subfolder…")
            enabled: (bar.notes.folderNames ?? []).includes(bar.notes.folder ?? "") && (bar.notes.folder ?? "") !== "Notes" && (bar.notes.folder ?? "") !== ".deleted"
            onTriggered: bar.notes.newSubfolder(bar.notes.folder)
        }
        Platform.MenuItem {
            text: (bar.notes.selectedTags ?? []).length > 0 ? qsTr("Create Smart Folder…") : qsTr("New Smart Folder…")
            shortcut: "Ctrl+Alt+N"
            onTriggered: bar.notes.act("newSmartFolder", () => (bar.notes.selectedTags ?? []).length > 0 ? bar.notes.newSmartFolderFromTags(bar.notes.selectedTags) : bar.notes.newSmartFolder())
        }
        Platform.MenuItem {
            text: qsTr("Edit Smart Folder…")
            visible: String(bar.notes.folder ?? "").startsWith("smart:")
            onTriggered: bar.notes.editSmartFolder(String(bar.notes.folder).slice(6))
        }
        Platform.MenuItem {
            text: qsTr("Rename Folder…")
            enabled: (bar.notes.folderNames ?? []).includes(bar.notes.folder ?? "")
            onTriggered: bar.notes.act("renameFolder", bar.notes.askRenameFolder)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.notes.act("close", bar.notes.close) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.notes.open?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note")
            enabled: bar.notes.open !== null && !bar.notes.inDeleted
            onTriggered: bar.notes.togglePin(bar.notes.chosen)
        }
        Platform.MenuItem {
            text: qsTr("Duplicate Note")
            shortcut: "Ctrl+D"
            enabled: !bar.notes.alertOpen && bar.notes.open !== null && !bar.notes.inDeleted && !bar.notes.isChosenLocked
            onTriggered: bar.notes.act("duplicate", () => bar.notes.duplicateNote(bar.notes.chosen))
        }
        Platform.MenuItem {
            text: bar.notes.isChosenLocked ? qsTr("Remove Lock…") : qsTr("Lock Note…")
            enabled: bar.notes.open !== null && !bar.notes.inDeleted
            onTriggered: bar.notes.isChosenLocked ? bar.notes.removeLock(bar.notes.chosen) : bar.notes.lockNote(bar.notes.chosen)
        }
        Platform.MenuItem {
            text: qsTr("Close All Locked Notes")
            shortcut: "Ctrl+Alt+L"
            enabled: bar.notes.hasUnlockedLockedNotes
            onTriggered: bar.notes.act("closeLocked", bar.notes.closeAllLockedNotes)
        }
        Platform.MenuItem { text: qsTr("Recover Note"); enabled: bar.notes.open !== null && bar.notes.inDeleted; onTriggered: bar.notes.recover(bar.notes.chosen) }
        Platform.MenuItem {
            text: bar.notes.inDeleted ? qsTr("Delete Note Permanently…") : qsTr("Delete Note")
            enabled: bar.notes.open !== null
            onTriggered: bar.notes.deleteNote(bar.notes.chosen)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Import to Notes…"); onTriggered: bar.notes.importNotes() }
        Platform.MenuItem { text: qsTr("Export as Markdown…"); enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.exportMarkdown() }
        Platform.MenuItem { text: qsTr("Export as PDF…"); enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.exportPdf() }
        Menu {
            title: qsTr("Share")
            enabled: bar.notes.open !== null && !bar.notes.isChosenLocked
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.shareNote("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.shareNote("messages") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.notes.open !== null && !bar.notes.isChosenLocked; onTriggered: bar.notes.act("print", bar.notes.printOut) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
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
            text: editMenu.preferNoteUndo && bar.notes.undoNoteActionLabel !== "" ? qsTr("Undo %1").arg(bar.notes.undoNoteActionLabel) : qsTr("Undo")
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
            text: editMenu.preferNoteRedo && bar.notes.redoNoteActionLabel !== "" ? qsTr("Redo %1").arg(bar.notes.redoNoteActionLabel) : qsTr("Redo")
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
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.secretField && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0) : (bar.can && (bar.edit?.selectedText ?? "") !== ""))
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField && !editMenu.field.readOnly) editMenu.field.cut(); } else bar.notes.clip("cut"); }
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.secretField && String(editMenu.field.selectedText || "").length > 0) : ((bar.edit?.selectedText ?? "") !== ""))
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField) editMenu.field.copy(); } else bar.notes.clip("copy"); }
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : bar.can)
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly) editMenu.field.paste(); } else bar.notes.clip("paste"); }
        }
        Platform.MenuItem { text: qsTr("Paste and Match Style"); shortcut: "Ctrl+Alt+Shift+V"; enabled: !bar.notes.sketchOpen && editMenu.field === null && bar.can; onTriggered: bar.notes.act("pastePlain", () => bar.notes.clip("pastePlain")) }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: !bar.notes.sketchOpen && (editMenu.field !== null ? String(editMenu.field.text || "").length > 0 : (bar.notes.open !== null))
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.edit.selectAll()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Attach File…"); shortcut: "Ctrl+Shift+A"; enabled: bar.can; onTriggered: bar.notes.act("attach", bar.notes.attach) }
        Platform.MenuItem { text: qsTr("Insert Sketch…"); enabled: bar.can; onTriggered: bar.notes.act("sketch", bar.notes.toggleSketch) }
        Platform.MenuItem { text: bar.notes.currentLink !== "" ? qsTr("Edit Link…") : qsTr("Add Link…"); shortcut: "Ctrl+K"; enabled: bar.can; onTriggered: bar.notes.act("link", bar.notes.addLink) }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Find")
            Platform.MenuItem { text: qsTr("Note List Search…"); shortcut: "Ctrl+Alt+F"; onTriggered: bar.notes.act("search", bar.notes.search) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Find…"); shortcut: "Ctrl+F"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("find", () => bar.notes.find(false)) }
            Platform.MenuItem { text: qsTr("Find and Replace…"); shortcut: "Ctrl+Shift+F"; enabled: bar.can; onTriggered: bar.notes.act("replace", () => bar.notes.find(true)) }
            Platform.MenuItem { text: qsTr("Find Next"); shortcut: "Ctrl+G"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("findNext", () => bar.notes.findNext(1)) }
            Platform.MenuItem { text: qsTr("Find Previous"); shortcut: "Ctrl+Shift+G"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("findPrevious", () => bar.notes.findNext(-1)) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Use Selection for Find"); shortcut: "Ctrl+E"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.notes.act("findSelection", bar.notes.findSelection) }
            Platform.MenuItem { text: qsTr("Jump to Selection"); shortcut: "Ctrl+J"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("jump", bar.notes.jump) }
        }
        Menu {
            title: qsTr("Spelling and Grammar")
            Platform.MenuItem { text: qsTr("Show Spelling and Grammar"); shortcut: "Ctrl+Shift+;"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("showSpelling", bar.notes.showSpelling) }
            Platform.MenuItem { text: qsTr("Check Document Now"); shortcut: "Ctrl+;"; enabled: bar.notes.open !== null; onTriggered: bar.notes.act("checkSpelling", bar.notes.checkSpelling) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Check Spelling While Typing"); checkable: true; checked: Prefs.spelling; onTriggered: Prefs.spelling = !Prefs.spelling }
            Platform.MenuItem { text: qsTr("Correct Spelling Automatically"); checkable: true; checked: Prefs.autoCorrect; onTriggered: Prefs.autoCorrect = !Prefs.autoCorrect }
        }
        Menu {
            title: qsTr("Substitutions")
            Platform.MenuItem { text: qsTr("Show Substitutions"); enabled: bar.notes.open !== null; onTriggered: bar.notes.showSubstitutions() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
            Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
            Platform.MenuItem { text: qsTr("Smart Links"); checkable: true; checked: Prefs.smartLinks; onTriggered: Prefs.smartLinks = !Prefs.smartLinks }
            Platform.MenuItem { text: qsTr("Data Detectors"); checkable: true; checked: Prefs.dataDetectors; onTriggered: Prefs.dataDetectors = !Prefs.dataDetectors }
            Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
        }
        Menu {
            title: qsTr("Transformations")
            Platform.MenuItem { text: qsTr("Make Upper Case"); enabled: bar.can; onTriggered: bar.notes.changeCase("upper") }
            Platform.MenuItem { text: qsTr("Make Lower Case"); enabled: bar.can; onTriggered: bar.notes.changeCase("lower") }
            Platform.MenuItem { text: qsTr("Capitalize"); enabled: bar.can; onTriggered: bar.notes.changeCase("capitalize") }
        }
        Menu {
            title: qsTr("Speech")
            Platform.MenuItem { text: qsTr("Start Speaking"); enabled: bar.notes.open !== null; onTriggered: bar.notes.startSpeaking() }
            Platform.MenuItem { text: qsTr("Stop Speaking"); enabled: App.speaking; onTriggered: bar.notes.stopSpeaking() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Insert Date and Time"); enabled: bar.can; onTriggered: bar.notes.insertDateTime() }
    }
    Menu {
        title: qsTr("Format")
        Kind { text: qsTr("Title"); kind: "title"; shortcut: "Ctrl+Shift+T" }
        Kind { text: qsTr("Heading"); kind: "heading"; shortcut: "Ctrl+Shift+H" }
        Kind { text: qsTr("Subheading"); kind: "subheading"; shortcut: "Ctrl+Shift+J" }
        Kind { text: qsTr("Body"); kind: "body"; shortcut: "Ctrl+Shift+B" }
        Kind { text: qsTr("Monostyled"); kind: "mono"; shortcut: "Ctrl+Shift+M" }
        Kind { text: qsTr("Bulleted List"); kind: "bullet"; shortcut: "Ctrl+Shift+7" }
        Kind { text: qsTr("Dashed List"); kind: "dash"; shortcut: "Ctrl+Shift+8" }
        Kind { text: qsTr("Numbered List"); kind: "number"; shortcut: "Ctrl+Shift+9" }
        Platform.MenuSeparator {}
        Kind { text: qsTr("Checklist"); kind: "check"; shortcut: "Ctrl+Shift+L" }
        Platform.MenuItem {
            text: bar.notes.currentChecked ? qsTr("Mark as Unchecked") : qsTr("Mark as Checked")
            shortcut: "Ctrl+Shift+U"
            enabled: bar.can && bar.notes.currentKind === "check"
            onTriggered: bar.notes.act("checked", () => bar.notes.format("checked", false))
        }
        Menu {
            title: qsTr("More")
            enabled: bar.can
            Platform.MenuItem { text: qsTr("Move Checked to Bottom"); enabled: bar.can; onTriggered: bar.notes.format("moveChecked", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Check All"); enabled: bar.can; onTriggered: bar.notes.format("checkAll", false) }
            Platform.MenuItem { text: qsTr("Uncheck All"); enabled: bar.can; onTriggered: bar.notes.format("uncheckAll", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Delete Checked"); enabled: bar.can; onTriggered: bar.notes.format("deleteChecked", false) }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Block Quote")
            shortcut: "Ctrl+'"
            checkable: true
            checked: bar.notes.currentQuote
            enabled: bar.can
            onTriggered: bar.notes.act("quote", () => bar.notes.format("quote", false))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Table"); shortcut: "Ctrl+Alt+T"; enabled: bar.can && !bar.notes.inTable; onTriggered: bar.notes.act("table", () => bar.notes.table("insert")) }
        Platform.MenuItem { text: qsTr("Convert to Text"); enabled: bar.can && bar.notes.inTable; onTriggered: bar.notes.table("text") }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Font")
            Platform.MenuItem { text: qsTr("Bold"); shortcut: "Ctrl+B"; enabled: bar.can; onTriggered: bar.notes.act("bold", () => bar.notes.format("bold", false)) }
            Platform.MenuItem { text: qsTr("Italic"); shortcut: "Ctrl+I"; enabled: bar.can; onTriggered: bar.notes.act("italic", () => bar.notes.format("italic", false)) }
            Platform.MenuItem { text: qsTr("Underline"); shortcut: "Ctrl+U"; enabled: bar.can; onTriggered: bar.notes.act("underline", () => bar.notes.format("underline", false)) }
            Platform.MenuItem { text: qsTr("Strikethrough"); enabled: bar.can; onTriggered: bar.notes.format("strike", false) }
        }
        Menu {
            title: qsTr("Highlight")
            enabled: bar.can
            Platform.MenuItem { text: qsTr("Purple"); shortcut: "Ctrl+Shift+E"; enabled: bar.can; onTriggered: bar.notes.act("highlightPurple", () => bar.notes.format("highlight:purple", false)) }
            Platform.MenuItem { text: qsTr("Pink"); enabled: bar.can; onTriggered: bar.notes.format("highlight:pink", false) }
            Platform.MenuItem { text: qsTr("Orange"); enabled: bar.can; onTriggered: bar.notes.format("highlight:orange", false) }
            Platform.MenuItem { text: qsTr("Mint"); enabled: bar.can; onTriggered: bar.notes.format("highlight:mint", false) }
            Platform.MenuItem { text: qsTr("Blue"); enabled: bar.can; onTriggered: bar.notes.format("highlight:blue", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Remove Highlight"); enabled: bar.can; onTriggered: bar.notes.format("highlight:", false) }
        }
        Menu {
            title: qsTr("Indentation")
            Platform.MenuItem { text: qsTr("Increase"); shortcut: "Ctrl+]"; enabled: bar.can; onTriggered: bar.notes.act("in", () => bar.notes.format("in", false)) }
            Platform.MenuItem { text: qsTr("Decrease"); shortcut: "Ctrl+["; enabled: bar.can; onTriggered: bar.notes.act("out", () => bar.notes.format("out", false)) }
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Math Results")
            Platform.MenuItem { text: qsTr("Insert Results"); checkable: true; checked: Prefs.mathResults === "insert"; onTriggered: Prefs.mathResults = "insert" }
            Platform.MenuItem { text: qsTr("Suggest Results"); checkable: true; checked: Prefs.mathResults === "suggest"; onTriggered: Prefs.mathResults = "suggest" }
            Platform.MenuItem { text: qsTr("Off"); checkable: true; checked: Prefs.mathResults === "off"; onTriggered: Prefs.mathResults = "off" }
        }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("as List"); shortcut: "Ctrl+1"; checkable: true; checked: bar.notes.viewMode === "list"; onTriggered: bar.notes.act("viewList", () => bar.notes.setViewMode("list")) }
        Platform.MenuItem { text: qsTr("as Gallery"); shortcut: "Ctrl+2"; checkable: true; checked: bar.notes.viewMode === "gallery"; onTriggered: bar.notes.act("viewGallery", () => bar.notes.setViewMode("gallery")) }
        Platform.MenuItem { text: bar.notes.viewMode === "attachments" ? qsTr("Hide Attachments Browser") : qsTr("Show Attachments Browser"); shortcut: "Ctrl+3"; checkable: true; checked: bar.notes.viewMode === "attachments"; onTriggered: bar.notes.act("viewAttachments", () => bar.notes.setViewMode(bar.notes.viewMode === "attachments" ? "list" : "attachments")) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.notes.sidebarShown ? qsTr("Hide Folders") : qsTr("Show Folders"); shortcut: "Ctrl+Alt+S"; onTriggered: bar.notes.act("folders", bar.notes.toggleFolders) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Sort by Date Edited"); checkable: true; checked: Prefs.sortBy === "edited"; onTriggered: Prefs.sortBy = "edited" }
        Platform.MenuItem { text: qsTr("Sort by Date Created"); checkable: true; checked: Prefs.sortBy === "created"; onTriggered: Prefs.sortBy = "created" }
        Platform.MenuItem { text: qsTr("Sort by Title"); checkable: true; checked: Prefs.sortBy === "title"; onTriggered: Prefs.sortBy = "title" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Group Notes by Date"); checkable: true; checked: Prefs.grouped; enabled: Prefs.sortBy !== "title"; onTriggered: Prefs.grouped = !Prefs.grouped }
        Platform.MenuItem { text: qsTr("Show Word Count"); checkable: true; checked: Prefs.showWordCount; onTriggered: Prefs.showWordCount = !Prefs.showWordCount }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.notes.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.notes.visibility === Window.FullScreen ? bar.notes.showNormal() : bar.notes.showFullScreen() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.notes.act("minimize", bar.notes.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.notes.toggleZoom() }
        Platform.MenuSeparator {}
        // The main window back, once it was closed with notes in windows
        // of their own (while it is up, the menu bar lists it below).
        Platform.MenuItem { text: qsTr("Notes"); shortcut: "Ctrl+0"; visible: !bar.notes.mainShown; onTriggered: bar.notes.act("main", bar.notes.showMain) }
        Platform.MenuItem { text: qsTr("Open Note in New Window"); enabled: bar.notes.canWindow; onTriggered: bar.notes.openWindow(bar.notes.chosen) }
    }
}
