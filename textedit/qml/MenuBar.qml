import QtQuick
import Qt.labs.platform as Platform
import TextEditor

// A window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Preview's MenuBar.qml). Ctrl is Command here. The
// keys the text takes itself (cut, copy, paste, undo, select all) are only
// named here; the others are the window's own shortcuts too, and
// EditorWindow.act runs each once.
Platform.MenuBar {
    id: bar

    required property var doc
    readonly property bool rich: doc.rich
    // Rich text that may be changed (not under Format ▸ Prevent Editing):
    // what the rows that change it ask.
    readonly property bool styled: doc.styled
    readonly property bool locked: doc.readOnly
    readonly property var edit: doc.edit

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.doc.shellOpen = true
        onAboutToHide: bar.doc.shellOpen = false
        title: "TextEdit"
        Platform.MenuItem { text: "About TextEdit"; onTriggered: About.show("TextEdit", "org.ambrosia.textedit") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: bar.doc.act("settings", () => Preferences.show("TextEditor", "SettingsWindow")) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.doc.menusOpen += 1
        onAboutToHide: bar.doc.menusOpen = Math.max(0, bar.doc.menusOpen - 1)
    }
    // A menu inside a menu inside a menu can't be written where it goes:
    // Qt makes it before the one it is in has anything to make it from,
    // as a menu of another kind, which the bar's menus over D-Bus can't
    // hold (the program fell over as soon as the bar asked what was in
    // it). So each is made empty once the bar is whole, put in after the
    // row it follows, and then given its rows, which are written here.
    Component {
        id: emptyMenu
        Menu {}
    }
    function nest(within, after, title, rows) {
        let at = within.items.length;
        for (let i = 0; i < within.items.length; ++i) {
            if (within.items[i] === after)
                at = i + 1;
        }
        const menu = emptyMenu.createObject(bar, { title: title });
        within.insertMenu(at, menu);
        for (const row of rows)
            menu.addItem(row);
    }
    // Format ▸ Font ▸ Kern, Ligatures and Baseline, as AppKit's text view
    // does each (src/editor.cpp, which says why Baseline has no Raise and
    // Lower).
    property list<QtObject> kernRows: [
        Platform.MenuItem { text: "Use Default"; enabled: bar.styled; onTriggered: bar.doc.editor.kern("default") },
        Platform.MenuItem { text: "Use None"; enabled: bar.styled; onTriggered: bar.doc.editor.kern("none") },
        Platform.MenuItem { text: "Tighten"; shortcut: "Ctrl+Alt+["; enabled: bar.styled; onTriggered: bar.doc.act("tighten", () => bar.doc.editor.kern("tighten")) },
        Platform.MenuItem { text: "Loosen"; shortcut: "Ctrl+Alt+]"; enabled: bar.styled; onTriggered: bar.doc.act("loosen", () => bar.doc.editor.kern("loosen")) }
    ]
    property list<QtObject> ligatureRows: [
        Platform.MenuItem { text: "Use Default"; enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("default") },
        Platform.MenuItem { text: "Use None"; enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("none") },
        Platform.MenuItem { text: "Use All"; enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("all") }
    ]
    property list<QtObject> baselineRows: [
        Platform.MenuItem { text: "Use Default"; enabled: bar.styled; onTriggered: bar.doc.editor.script(0) },
        Platform.MenuItem { text: "Superscript"; enabled: bar.styled; onTriggered: bar.doc.editor.script(1) },
        Platform.MenuItem { text: "Subscript"; enabled: bar.styled; onTriggered: bar.doc.editor.script(-1) }
    ]
    property list<QtObject> highlightColorRows: [
        Platform.MenuItem { text: "Accent"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "default"; onTriggered: bar.doc.highlight("default") },
        Platform.MenuItem { text: "Purple"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "purple"; onTriggered: bar.doc.highlight("purple") },
        Platform.MenuItem { text: "Pink"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "pink"; onTriggered: bar.doc.highlight("pink") },
        Platform.MenuItem { text: "Orange"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "orange"; onTriggered: bar.doc.highlight("orange") },
        Platform.MenuItem { text: "Mint"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "mint"; onTriggered: bar.doc.highlight("mint") },
        Platform.MenuItem { text: "Blue"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "blue"; onTriggered: bar.doc.highlight("blue") },
        Platform.MenuSeparator {},
        Platform.MenuItem { text: "Remove Highlight"; enabled: bar.styled && bar.doc.editor.mark !== ""; onTriggered: bar.doc.highlight("") }
    ]
    // Format ▸ Text ▸ Writing Direction: the paragraph's, then the
    // selection's, under a heading each as a Mac's menu has them.
    readonly property bool chosen: bar.styled && (bar.edit?.selectedText ?? "") !== ""
    property list<QtObject> directionRows: [
        Platform.MenuItem { text: "Paragraph"; enabled: false },
        Platform.MenuItem { text: "Default"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === ""; onTriggered: bar.doc.editor.setDirection("") },
        Platform.MenuItem { text: "Left to Right"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === "ltr"; onTriggered: bar.doc.editor.setDirection("ltr") },
        Platform.MenuItem { text: "Right to Left"; enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === "rtl"; onTriggered: bar.doc.editor.setDirection("rtl") },
        Platform.MenuSeparator {},
        Platform.MenuItem { text: "Selection"; enabled: false },
        Platform.MenuItem { text: "Default"; enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === ""; onTriggered: bar.doc.textDirection("") },
        Platform.MenuItem { text: "Left to Right"; enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === "ltr"; onTriggered: bar.doc.textDirection("ltr") },
        Platform.MenuItem { text: "Right to Left"; enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === "rtl"; onTriggered: bar.doc.textDirection("rtl") }
    ]
    Component.onCompleted: {
        nest(fontMenu, highlightItem, "Highlight Color", highlightColorRows);
        nest(fontMenu, smallerRule, "Baseline", baselineRows);
        nest(fontMenu, smallerRule, "Ligatures", ligatureRows);
        nest(fontMenu, smallerRule, "Kern", kernRows);
        nest(textMenu, alignRule, "Writing Direction", directionRows);
    }

    Menu {
        title: "File"
        Platform.MenuItem { text: "New"; shortcut: "Ctrl+N"; onTriggered: bar.doc.act("new", () => bar.doc.app.newDocument()) }
        Platform.MenuItem { text: "Open…"; shortcut: "Ctrl+O"; onTriggered: bar.doc.act("open", () => App.chooseFiles()) }
        // The documents last opened or saved, newest first (the shell's
        // menus draw no icons, where a Mac's has each document's).
        Menu {
            id: recentMenu
            title: "Open Recent"
            Instantiator {
                model: App.recents
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: bar.doc.app.open([modelData.url])
                }
                onObjectAdded: (index, object) => recentMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => recentMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: App.recents.length > 0 }
            Platform.MenuItem { text: "Clear Menu"; enabled: App.recents.length > 0; onTriggered: App.clearRecents() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: bar.doc.act("close", bar.doc.close) }
        Platform.MenuItem { text: bar.doc.file === "" ? "Save…" : "Save"; shortcut: "Ctrl+S"; onTriggered: bar.doc.act("save", () => bar.doc.save(null)) }
        Platform.MenuItem { text: "Duplicate"; shortcut: "Ctrl+Shift+S"; onTriggered: bar.doc.act("duplicate", () => bar.doc.app.duplicate(bar.doc)) }
        Platform.MenuItem { text: "Rename…"; enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("rename", bar.doc.renameDocument) }
        Platform.MenuItem { text: "Move To…"; enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("move", bar.doc.moveDocument) }
        Platform.MenuItem { text: "Move to Trash"; shortcut: "Ctrl+Backspace"; enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("trash", bar.doc.trashDocument) }
        Platform.MenuItem { text: "Show in Files"; enabled: bar.doc.file !== ""; onTriggered: App.reveal(bar.doc.file) }
        // (A Mac lists a document's earlier versions here too; this one
        // has the file as it was last saved.)
        Menu {
            title: "Revert To"
            Platform.MenuItem { text: "Last Saved"; enabled: bar.doc.file !== "" && bar.doc.edited; onTriggered: bar.doc.revert() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Export as PDF…"; onTriggered: bar.doc.exportPdf() }
        Menu {
            title: "Share"
            Platform.MenuItem { text: "Mail"; onTriggered: bar.doc.shareDocument("mail") }
            Platform.MenuItem { text: "Messages"; onTriggered: bar.doc.shareDocument("messages") }
            Platform.MenuItem { text: "Notes"; onTriggered: bar.doc.shareDocument("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.doc.propertiesShown ? "Hide Properties" : "Show Properties"; shortcut: "Ctrl+Alt+P"; onTriggered: bar.doc.act("properties", bar.doc.showProperties) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Page Setup…"; shortcut: "Ctrl+Shift+P"; onTriggered: bar.doc.act("pageSetup", bar.doc.pageSetup) }
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; onTriggered: bar.doc.act("print", bar.doc.printOut) }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: {
            const f = bar.doc.activeFocusItem;
            return (f && f !== bar.edit && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
        }
        readonly property bool secretField: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field !== null ? "Undo" : (bar.doc.readOnlyUndo.length > 0 ? (bar.locked ? "Undo Prevent Editing" : "Undo Allow Editing") : "Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canUndo)) : bar.doc.canUndoAction
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly && editMenu.field.canUndo) editMenu.field.undo(); } else bar.doc.undoAction(); }
        }
        Platform.MenuItem {
            text: editMenu.field !== null ? "Redo" : (bar.doc.readOnlyRedo.length > 0 ? (bar.locked ? "Redo Allow Editing" : "Redo Prevent Editing") : "Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canRedo)) : bar.doc.canRedoAction
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly && editMenu.field.canRedo) editMenu.field.redo(); } else bar.doc.redoAction(); }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Cut"
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null ? (!editMenu.secretField && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0) : (!bar.locked && (bar.edit?.selectedText ?? "") !== "")
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField && !editMenu.field.readOnly) editMenu.field.cut(); } else bar.doc.cut(); }
        }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secretField && String(editMenu.field.selectedText || "").length > 0) : ((bar.edit?.selectedText ?? "") !== "")
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField) editMenu.field.copy(); } else bar.doc.copy(); }
        }
        Platform.MenuItem {
            text: "Paste"
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : bar.doc.canPaste
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly) editMenu.field.paste(); } else bar.doc.paste(); }
        }
        Platform.MenuItem { text: "Paste and Match Style"; shortcut: "Ctrl+Alt+Shift+V"; enabled: editMenu.field === null && !bar.locked && (bar.edit?.canPaste ?? false); onTriggered: bar.doc.act("pastePlain", bar.doc.pastePlain) }
        Platform.MenuItem {
            text: "Delete"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0) : (!bar.locked && (bar.edit?.selectedText ?? "") !== "")
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.field.readOnly && typeof editMenu.field.remove === "function")
                        editMenu.field.remove(editMenu.field.selectionStart, editMenu.field.selectionEnd);
                } else {
                    bar.edit.remove(bar.edit.selectionStart, bar.edit.selectionEnd);
                }
            }
        }
        Platform.MenuItem {
            text: "Select All"
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null ? String(editMenu.field.text || "").length > 0 : true
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.edit.selectAll()
        }
        Platform.MenuSeparator {}
        Menu {
            title: "Insert"
            Platform.MenuItem { text: "Line Break"; enabled: !bar.locked; onTriggered: bar.doc.insertBreak("line") }
            Platform.MenuItem { text: "Paragraph Break"; enabled: !bar.locked; onTriggered: bar.doc.insertBreak("paragraph") }
            Platform.MenuItem { text: "Page Break"; enabled: !bar.locked; onTriggered: bar.doc.insertBreak("page") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Date and Time"; enabled: !bar.locked; onTriggered: bar.doc.insertDateTime() }
        }
        Platform.MenuItem { text: "Attach Files…"; shortcut: "Ctrl+Shift+A"; enabled: bar.styled; onTriggered: bar.doc.act("attach", bar.doc.attach) }
        Platform.MenuItem { text: "Link…"; shortcut: "Ctrl+K"; enabled: bar.styled; onTriggered: bar.doc.act("link", bar.doc.link) }
        Platform.MenuSeparator {}
        Menu {
            title: "Find"
            Platform.MenuItem { text: "Find…"; shortcut: "Ctrl+F"; onTriggered: bar.doc.act("find", () => bar.doc.find(false)) }
            Platform.MenuItem { text: "Find and Replace…"; shortcut: "Ctrl+Alt+F"; onTriggered: bar.doc.act("findReplace", () => bar.doc.find(true)) }
            Platform.MenuItem { text: "Find Next"; shortcut: "Ctrl+G"; enabled: bar.doc.hasFindQuery; onTriggered: bar.doc.act("findNext", () => bar.doc.findNext(1)) }
            Platform.MenuItem { text: "Find Previous"; shortcut: "Ctrl+Shift+G"; enabled: bar.doc.hasFindQuery; onTriggered: bar.doc.act("findPrevious", () => bar.doc.findNext(-1)) }
            Platform.MenuItem { text: "Use Selection for Find"; shortcut: "Ctrl+E"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.doc.act("useSelection", bar.doc.useSelection) }
            Platform.MenuItem { text: "Jump to Selection"; shortcut: "Ctrl+J"; onTriggered: bar.doc.act("jump", bar.doc.reveal) }
            Platform.MenuItem { text: "Select Line…"; shortcut: "Ctrl+L"; onTriggered: bar.doc.act("selectLine", bar.doc.showSelectLine) }
        }
        Menu {
            title: "Spelling and Grammar"
            Platform.MenuItem { text: "Show Spelling and Grammar"; shortcut: "Ctrl+Shift+;"; onTriggered: bar.doc.act("showSpelling", bar.doc.showSpelling) }
            Platform.MenuItem { text: "Check Document Now"; shortcut: "Ctrl+;"; onTriggered: bar.doc.act("checkSpelling", bar.doc.checkSpelling) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Check Spelling While Typing"; checkable: true; checked: Prefs.spelling; onTriggered: Prefs.spelling = !Prefs.spelling }
            Platform.MenuItem { text: "Correct Spelling Automatically"; checkable: true; checked: Prefs.autoCorrect; onTriggered: Prefs.autoCorrect = !Prefs.autoCorrect }
        }
        // For this window; what a new one starts with is in Settings.
        Menu {
            title: "Substitutions"
            Platform.MenuItem { text: "Show Substitutions"; onTriggered: bar.doc.showSubstitutions() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Smart Copy/Paste"; checkable: true; checked: bar.doc.smartCopyPaste; onTriggered: bar.doc.smartCopyPaste = !bar.doc.smartCopyPaste }
            Platform.MenuItem { text: "Smart Quotes"; checkable: true; checked: bar.doc.smartQuotes; onTriggered: bar.doc.smartQuotes = !bar.doc.smartQuotes }
            Platform.MenuItem { text: "Smart Dashes"; checkable: true; checked: bar.doc.smartDashes; onTriggered: bar.doc.smartDashes = !bar.doc.smartDashes }
            Platform.MenuItem { text: "Smart Links"; checkable: true; enabled: bar.rich; checked: bar.doc.smartLinks; onTriggered: bar.doc.smartLinks = !bar.doc.smartLinks }
            Platform.MenuItem { text: "Data Detectors"; checkable: true; checked: bar.doc.dataDetectors; onTriggered: bar.doc.dataDetectors = !bar.doc.dataDetectors }
            Platform.MenuItem { text: "Text Replacement"; checkable: true; checked: bar.doc.textReplacement; onTriggered: bar.doc.textReplacement = !bar.doc.textReplacement }
        }
        Menu {
            title: "Transformations"
            Platform.MenuItem { text: "Make Upper Case"; enabled: !bar.locked; onTriggered: bar.doc.transform("upper") }
            Platform.MenuItem { text: "Make Lower Case"; enabled: !bar.locked; onTriggered: bar.doc.transform("lower") }
            Platform.MenuItem { text: "Capitalize"; enabled: !bar.locked; onTriggered: bar.doc.transform("capitalize") }
        }
        Menu {
            title: "Speech"
            Platform.MenuItem { text: "Start Speaking"; enabled: (bar.edit?.length ?? 0) > 0; onTriggered: bar.doc.startSpeaking() }
            Platform.MenuItem { text: "Stop Speaking"; enabled: App.speaking; onTriggered: bar.doc.stopSpeaking() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.doc.showWordCount ? "Hide Word Count" : "Show Word Count"
            onTriggered: bar.doc.showWordCount = !bar.doc.showWordCount
        }
    }
    Menu {
        title: "Format"
        Menu {
            id: fontMenu
            title: "Font"
            Platform.MenuItem { text: "Show Fonts"; shortcut: "Ctrl+T"; enabled: bar.rich; onTriggered: bar.doc.act("fonts", bar.doc.showFonts) }
            Platform.MenuItem { text: "Bold"; shortcut: "Ctrl+B"; enabled: bar.styled; onTriggered: bar.doc.act("bold", () => bar.doc.format("bold")) }
            Platform.MenuItem { text: "Italic"; shortcut: "Ctrl+I"; enabled: bar.styled; onTriggered: bar.doc.act("italic", () => bar.doc.format("italic")) }
            Platform.MenuItem { text: "Underline"; shortcut: "Ctrl+U"; enabled: bar.styled; onTriggered: bar.doc.act("underline", () => bar.doc.format("underline")) }
            // (A Mac has Outline before it: Qt Quick draws no outline.)
            Platform.MenuItem { id: highlightItem; text: "Highlight"; enabled: bar.styled; onTriggered: bar.doc.highlight() }
            Platform.MenuItem { text: "Styles…"; enabled: bar.styled; onTriggered: bar.doc.showStyles() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Bigger"; shortcut: "Ctrl++"; enabled: bar.styled; onTriggered: bar.doc.act("bigger", () => bar.doc.format("bigger")) }
            Platform.MenuItem { text: "Smaller"; shortcut: "Ctrl+-"; enabled: bar.styled; onTriggered: bar.doc.act("smaller", () => bar.doc.format("smaller")) }
            // (Kern, Ligatures and Baseline go in after this line: nest.)
            Platform.MenuSeparator { id: smallerRule }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Show Colors"; shortcut: "Ctrl+Shift+C"; enabled: bar.rich; onTriggered: bar.doc.act("colors", bar.doc.showColors) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Copy Style"; shortcut: "Ctrl+Alt+C"; enabled: bar.rich; onTriggered: bar.doc.act("copyStyle", bar.doc.editor.copyStyle) }
            Platform.MenuItem { text: "Paste Style"; shortcut: "Ctrl+Alt+V"; enabled: bar.styled; onTriggered: bar.doc.act("pasteStyle", bar.doc.editor.pasteStyle) }
        }
        Menu {
            id: textMenu
            title: "Text"
            Platform.MenuItem { text: "Align Left"; shortcut: "Ctrl+{"; enabled: bar.styled; onTriggered: bar.doc.act("left", () => bar.doc.format("left")) }
            Platform.MenuItem { text: "Center"; shortcut: "Ctrl+|"; enabled: bar.styled; onTriggered: bar.doc.act("center", () => bar.doc.format("center")) }
            Platform.MenuItem { text: "Justify"; enabled: bar.styled; onTriggered: bar.doc.format("justify") }
            Platform.MenuItem { text: "Align Right"; shortcut: "Ctrl+}"; enabled: bar.styled; onTriggered: bar.doc.act("right", () => bar.doc.format("right")) }
            // (Writing Direction goes in after this line: nest.)
            Platform.MenuSeparator { id: alignRule }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: bar.doc.ruled ? "Hide Ruler" : "Show Ruler"; shortcut: "Ctrl+R"; enabled: bar.rich; onTriggered: bar.doc.act("ruler", () => bar.doc.ruled = !bar.doc.ruled) }
            Platform.MenuItem { text: "Copy Ruler"; shortcut: "Meta+Ctrl+C"; enabled: bar.rich; onTriggered: bar.doc.act("copyRuler", bar.doc.editor.copyRuler) }
            Platform.MenuItem { text: "Paste Ruler"; shortcut: "Meta+Ctrl+V"; enabled: bar.styled; onTriggered: bar.doc.act("pasteRuler", bar.doc.editor.pasteRuler) }
            Platform.MenuItem { text: "Ruler Marker…"; enabled: bar.styled && bar.doc.ruled && bar.doc.editor.listMarker === ""; onTriggered: bar.doc.openRulerMarkerSheet("Left Tab Stop", 0) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Spacing…"; enabled: bar.styled; onTriggered: bar.doc.showSpacing() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.rich ? "Make Plain Text" : "Make Rich Text"; shortcut: "Ctrl+Shift+T"; enabled: !bar.locked; onTriggered: bar.doc.act("toggleRich", bar.doc.toggleRich) }
        Platform.MenuItem { text: bar.locked ? "Allow Editing" : "Prevent Editing"; onTriggered: bar.doc.toggleReadOnly() }
        Platform.MenuItem { text: bar.doc.paged ? "Wrap to Window" : "Wrap to Page"; shortcut: "Ctrl+Shift+W"; onTriggered: bar.doc.act("wrap", () => bar.doc.paged = !bar.doc.paged) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "List…"; enabled: bar.styled; onTriggered: bar.doc.showList() }
        Platform.MenuItem { text: "Table…"; enabled: bar.styled; onTriggered: bar.doc.showTable() }
        Platform.MenuSeparator {}
        Menu {
            title: "Math Results"
            Platform.MenuItem { text: "Insert Results"; checkable: true; checked: Prefs.mathResults === "insert"; onTriggered: Prefs.mathResults = "insert" }
            Platform.MenuItem { text: "Suggest Results"; checkable: true; checked: Prefs.mathResults === "suggest"; onTriggered: Prefs.mathResults = "suggest" }
            Platform.MenuItem { text: "Off"; checkable: true; checked: Prefs.mathResults === "off"; onTriggered: Prefs.mathResults = "off" }
        }
    }
    // View, as a Mac's TextEdit has it between Format and Window. The
    // first row is there in Dark alone, as on a Mac: the paper dark as
    // the window is, or white (for every window, and kept).
    Menu {
        title: "View"
        Platform.MenuItem { text: "Use Dark Background for Windows"; visible: Look.dark; checkable: true; checked: Prefs.darkBackground; onTriggered: Prefs.darkBackground = !Prefs.darkBackground }
        Platform.MenuSeparator { visible: Look.dark }
        Platform.MenuItem { text: "Actual Size"; shortcut: "Ctrl+0"; onTriggered: bar.doc.act("actualSize", () => bar.doc.setZoom(1)) }
        Platform.MenuItem { text: "Zoom In"; shortcut: "Ctrl+Shift+."; enabled: bar.doc.zoomTo < 16; onTriggered: bar.doc.act("zoomIn", bar.doc.zoomIn) }
        Platform.MenuItem { text: "Zoom Out"; shortcut: "Ctrl+Shift+,"; enabled: bar.doc.zoomTo > 0.25; onTriggered: bar.doc.act("zoomOut", bar.doc.zoomOut) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.doc.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.doc.visibility === Window.FullScreen ? bar.doc.showNormal() : bar.doc.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.doc.act("minimize", bar.doc.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.doc.toggleZoom() }
    }
}
