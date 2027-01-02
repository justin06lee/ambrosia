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
        title: qsTr("TextEdit")
        Platform.MenuItem { text: qsTr("About TextEdit"); onTriggered: About.show("TextEdit", "org.ambrosia.textedit") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.doc.act("settings", () => Preferences.show("TextEditor", "SettingsWindow")) }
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
        Platform.MenuItem { text: qsTr("Use Default"); enabled: bar.styled; onTriggered: bar.doc.editor.kern("default") },
        Platform.MenuItem { text: qsTr("Use None"); enabled: bar.styled; onTriggered: bar.doc.editor.kern("none") },
        Platform.MenuItem { text: qsTr("Tighten"); shortcut: "Ctrl+Alt+["; enabled: bar.styled; onTriggered: bar.doc.act("tighten", () => bar.doc.editor.kern("tighten")) },
        Platform.MenuItem { text: qsTr("Loosen"); shortcut: "Ctrl+Alt+]"; enabled: bar.styled; onTriggered: bar.doc.act("loosen", () => bar.doc.editor.kern("loosen")) }
    ]
    property list<QtObject> ligatureRows: [
        Platform.MenuItem { text: qsTr("Use Default"); enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("default") },
        Platform.MenuItem { text: qsTr("Use None"); enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("none") },
        Platform.MenuItem { text: qsTr("Use All"); enabled: bar.styled; onTriggered: bar.doc.editor.ligatures("all") }
    ]
    property list<QtObject> baselineRows: [
        Platform.MenuItem { text: qsTr("Use Default"); enabled: bar.styled; onTriggered: bar.doc.editor.script(0) },
        Platform.MenuItem { text: qsTr("Superscript"); enabled: bar.styled; onTriggered: bar.doc.editor.script(1) },
        Platform.MenuItem { text: qsTr("Subscript"); enabled: bar.styled; onTriggered: bar.doc.editor.script(-1) }
    ]
    property list<QtObject> highlightColorRows: [
        Platform.MenuItem { text: qsTr("Accent"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "default"; onTriggered: bar.doc.highlight("default") },
        Platform.MenuItem { text: qsTr("Purple"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "purple"; onTriggered: bar.doc.highlight("purple") },
        Platform.MenuItem { text: qsTr("Pink"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "pink"; onTriggered: bar.doc.highlight("pink") },
        Platform.MenuItem { text: qsTr("Orange"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "orange"; onTriggered: bar.doc.highlight("orange") },
        Platform.MenuItem { text: qsTr("Mint"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "mint"; onTriggered: bar.doc.highlight("mint") },
        Platform.MenuItem { text: qsTr("Blue"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.mark === "blue"; onTriggered: bar.doc.highlight("blue") },
        Platform.MenuSeparator {},
        Platform.MenuItem { text: qsTr("Remove Highlight"); enabled: bar.styled && bar.doc.editor.mark !== ""; onTriggered: bar.doc.highlight("") }
    ]
    // Format ▸ Text ▸ Writing Direction: the paragraph's, then the
    // selection's, under a heading each as a Mac's menu has them.
    readonly property bool chosen: bar.styled && (bar.edit?.selectedText ?? "") !== ""
    property list<QtObject> directionRows: [
        Platform.MenuItem { text: qsTr("Paragraph"); enabled: false },
        Platform.MenuItem { text: qsTr("Default"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === ""; onTriggered: bar.doc.editor.setDirection("") },
        Platform.MenuItem { text: qsTr("Left to Right"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === "ltr"; onTriggered: bar.doc.editor.setDirection("ltr") },
        Platform.MenuItem { text: qsTr("Right to Left"); enabled: bar.styled; checkable: true; checked: bar.rich && bar.doc.editor.direction === "rtl"; onTriggered: bar.doc.editor.setDirection("rtl") },
        Platform.MenuSeparator {},
        Platform.MenuItem { text: qsTr("Selection"); enabled: false },
        Platform.MenuItem { text: qsTr("Default"); enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === ""; onTriggered: bar.doc.textDirection("") },
        Platform.MenuItem { text: qsTr("Left to Right"); enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === "ltr"; onTriggered: bar.doc.textDirection("ltr") },
        Platform.MenuItem { text: qsTr("Right to Left"); enabled: bar.chosen; checkable: true; checked: bar.rich && bar.doc.editor.textDirection === "rtl"; onTriggered: bar.doc.textDirection("rtl") }
    ]
    Component.onCompleted: {
        nest(fontMenu, highlightItem, "Highlight Color", highlightColorRows);
        nest(fontMenu, smallerRule, "Baseline", baselineRows);
        nest(fontMenu, smallerRule, "Ligatures", ligatureRows);
        nest(fontMenu, smallerRule, "Kern", kernRows);
        nest(textMenu, alignRule, "Writing Direction", directionRows);
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New"); shortcut: "Ctrl+N"; onTriggered: bar.doc.act("new", () => bar.doc.app.newDocument()) }
        Platform.MenuItem { text: qsTr("Open…"); shortcut: "Ctrl+O"; onTriggered: bar.doc.act("open", () => App.chooseFiles()) }
        // The documents last opened or saved, newest first (the shell's
        // menus draw no icons, where a Mac's has each document's).
        Menu {
            id: recentMenu
            title: qsTr("Open Recent")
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
            Platform.MenuItem { text: qsTr("Clear Menu"); enabled: App.recents.length > 0; onTriggered: App.clearRecents() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.doc.act("close", bar.doc.close) }
        Platform.MenuItem { text: bar.doc.file === "" ? qsTr("Save…") : qsTr("Save"); shortcut: "Ctrl+S"; onTriggered: bar.doc.act("save", () => bar.doc.save(null)) }
        Platform.MenuItem { text: qsTr("Duplicate"); shortcut: "Ctrl+Shift+S"; onTriggered: bar.doc.act("duplicate", () => bar.doc.app.duplicate(bar.doc)) }
        Platform.MenuItem { text: qsTr("Rename…"); enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("rename", bar.doc.renameDocument) }
        Platform.MenuItem { text: qsTr("Move To…"); enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("move", bar.doc.moveDocument) }
        Platform.MenuItem { text: qsTr("Move to Trash"); enabled: bar.doc.file !== ""; onTriggered: bar.doc.act("trash", bar.doc.trashDocument) }
        Platform.MenuItem { text: qsTr("Show in Files"); enabled: bar.doc.file !== ""; onTriggered: App.reveal(bar.doc.file) }
        // (A Mac lists a document's earlier versions here too; this one
        // has the file as it was last saved.)
        Menu {
            title: qsTr("Revert To")
            Platform.MenuItem { text: qsTr("Last Saved"); enabled: bar.doc.file !== "" && bar.doc.edited; onTriggered: bar.doc.revert() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Export as PDF…"); onTriggered: bar.doc.exportPdf() }
        Menu {
            title: qsTr("Share")
            Platform.MenuItem { text: qsTr("Mail"); onTriggered: bar.doc.shareDocument("mail") }
            Platform.MenuItem { text: qsTr("Messages"); onTriggered: bar.doc.shareDocument("messages") }
            Platform.MenuItem { text: qsTr("Notes"); onTriggered: bar.doc.shareDocument("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.doc.propertiesShown ? qsTr("Hide Properties") : qsTr("Show Properties"); shortcut: "Ctrl+Alt+P"; onTriggered: bar.doc.act("properties", bar.doc.showProperties) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Page Setup…"); shortcut: "Ctrl+Shift+P"; onTriggered: bar.doc.act("pageSetup", bar.doc.pageSetup) }
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; onTriggered: bar.doc.act("print", bar.doc.printOut) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: {
            const f = bar.doc.activeFocusItem;
            return (f && f !== bar.edit && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
        }
        readonly property bool secretField: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field !== null ? qsTr("Undo") : (bar.doc.readOnlyUndo.length > 0 ? (bar.locked ? qsTr("Undo Prevent Editing") : qsTr("Undo Allow Editing")) : qsTr("Undo"))
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canUndo)) : bar.doc.canUndoAction
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly && editMenu.field.canUndo) editMenu.field.undo(); } else bar.doc.undoAction(); }
        }
        Platform.MenuItem {
            text: editMenu.field !== null ? qsTr("Redo") : (bar.doc.readOnlyRedo.length > 0 ? (bar.locked ? qsTr("Redo Allow Editing") : qsTr("Redo Prevent Editing")) : qsTr("Redo"))
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canRedo)) : bar.doc.canRedoAction
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly && editMenu.field.canRedo) editMenu.field.redo(); } else bar.doc.redoAction(); }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null ? (!editMenu.secretField && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0) : (!bar.locked && (bar.edit?.selectedText ?? "") !== "")
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField && !editMenu.field.readOnly) editMenu.field.cut(); } else bar.doc.cut(); }
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secretField && String(editMenu.field.selectedText || "").length > 0) : ((bar.edit?.selectedText ?? "") !== "")
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.secretField) editMenu.field.copy(); } else bar.doc.copy(); }
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : bar.doc.canPaste
            onTriggered: { if (editMenu.field !== null) { if (!editMenu.field.readOnly) editMenu.field.paste(); } else bar.doc.paste(); }
        }
        Platform.MenuItem { text: qsTr("Paste and Match Style"); shortcut: "Ctrl+Alt+Shift+V"; enabled: editMenu.field === null && !bar.locked && (bar.edit?.canPaste ?? false); onTriggered: bar.doc.act("pastePlain", bar.doc.pastePlain) }
        Platform.MenuItem {
            text: qsTr("Delete")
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
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null ? String(editMenu.field.text || "").length > 0 : true
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.edit.selectAll()
        }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Insert")
            Platform.MenuItem { text: qsTr("Line Break"); enabled: !bar.locked; onTriggered: bar.doc.insertBreak("line") }
            Platform.MenuItem { text: qsTr("Paragraph Break"); enabled: !bar.locked; onTriggered: bar.doc.insertBreak("paragraph") }
            Platform.MenuItem { text: qsTr("Page Break"); enabled: !bar.locked; onTriggered: bar.doc.insertBreak("page") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Date and Time"); enabled: !bar.locked; onTriggered: bar.doc.insertDateTime() }
        }
        Platform.MenuItem { text: qsTr("Attach Files…"); shortcut: "Ctrl+Shift+A"; enabled: bar.styled; onTriggered: bar.doc.act("attach", bar.doc.attach) }
        Platform.MenuItem { text: qsTr("Link…"); shortcut: "Ctrl+K"; enabled: bar.styled; onTriggered: bar.doc.act("link", bar.doc.link) }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Find")
            Platform.MenuItem { text: qsTr("Find…"); shortcut: "Ctrl+F"; onTriggered: bar.doc.act("find", () => bar.doc.find(false)) }
            Platform.MenuItem { text: qsTr("Find and Replace…"); shortcut: "Ctrl+Alt+F"; onTriggered: bar.doc.act("findReplace", () => bar.doc.find(true)) }
            Platform.MenuItem { text: qsTr("Find Next"); shortcut: "Ctrl+G"; enabled: bar.doc.hasFindQuery; onTriggered: bar.doc.act("findNext", () => bar.doc.findNext(1)) }
            Platform.MenuItem { text: qsTr("Find Previous"); shortcut: "Ctrl+Shift+G"; enabled: bar.doc.hasFindQuery; onTriggered: bar.doc.act("findPrevious", () => bar.doc.findNext(-1)) }
            Platform.MenuItem { text: qsTr("Use Selection for Find"); shortcut: "Ctrl+E"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.doc.act("useSelection", bar.doc.useSelection) }
            Platform.MenuItem { text: qsTr("Jump to Selection"); shortcut: "Ctrl+J"; onTriggered: bar.doc.act("jump", bar.doc.reveal) }
            Platform.MenuItem { text: qsTr("Select Line…"); shortcut: "Ctrl+L"; onTriggered: bar.doc.act("selectLine", bar.doc.showSelectLine) }
        }
        Menu {
            title: qsTr("Spelling and Grammar")
            Platform.MenuItem { text: qsTr("Show Spelling and Grammar"); shortcut: "Ctrl+Shift+;"; onTriggered: bar.doc.act("showSpelling", bar.doc.showSpelling) }
            Platform.MenuItem { text: qsTr("Check Document Now"); shortcut: "Ctrl+;"; onTriggered: bar.doc.act("checkSpelling", bar.doc.checkSpelling) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Check Spelling While Typing"); checkable: true; checked: Prefs.spelling; onTriggered: Prefs.spelling = !Prefs.spelling }
            Platform.MenuItem { text: qsTr("Correct Spelling Automatically"); checkable: true; checked: Prefs.autoCorrect; onTriggered: Prefs.autoCorrect = !Prefs.autoCorrect }
        }
        // For this window; what a new one starts with is in Settings.
        Menu {
            title: qsTr("Substitutions")
            Platform.MenuItem { text: qsTr("Show Substitutions"); onTriggered: bar.doc.showSubstitutions() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Smart Copy/Paste"); checkable: true; checked: bar.doc.smartCopyPaste; onTriggered: bar.doc.smartCopyPaste = !bar.doc.smartCopyPaste }
            Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: bar.doc.smartQuotes; onTriggered: bar.doc.smartQuotes = !bar.doc.smartQuotes }
            Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: bar.doc.smartDashes; onTriggered: bar.doc.smartDashes = !bar.doc.smartDashes }
            Platform.MenuItem { text: qsTr("Smart Links"); checkable: true; enabled: bar.rich; checked: bar.doc.smartLinks; onTriggered: bar.doc.smartLinks = !bar.doc.smartLinks }
            Platform.MenuItem { text: qsTr("Data Detectors"); checkable: true; checked: bar.doc.dataDetectors; onTriggered: bar.doc.dataDetectors = !bar.doc.dataDetectors }
            Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: bar.doc.textReplacement; onTriggered: bar.doc.textReplacement = !bar.doc.textReplacement }
        }
        Menu {
            title: qsTr("Transformations")
            Platform.MenuItem { text: qsTr("Make Upper Case"); enabled: !bar.locked; onTriggered: bar.doc.transform("upper") }
            Platform.MenuItem { text: qsTr("Make Lower Case"); enabled: !bar.locked; onTriggered: bar.doc.transform("lower") }
            Platform.MenuItem { text: qsTr("Capitalize"); enabled: !bar.locked; onTriggered: bar.doc.transform("capitalize") }
        }
        Menu {
            title: qsTr("Speech")
            Platform.MenuItem { text: qsTr("Start Speaking"); enabled: (bar.edit?.length ?? 0) > 0; onTriggered: bar.doc.startSpeaking() }
            Platform.MenuItem { text: qsTr("Stop Speaking"); enabled: App.speaking; onTriggered: bar.doc.stopSpeaking() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.doc.showWordCount ? qsTr("Hide Word Count") : qsTr("Show Word Count")
            onTriggered: bar.doc.showWordCount = !bar.doc.showWordCount
        }
    }
    Menu {
        title: qsTr("Format")
        Menu {
            id: fontMenu
            title: qsTr("Font")
            Platform.MenuItem { text: qsTr("Show Fonts"); shortcut: "Ctrl+T"; enabled: bar.rich; onTriggered: bar.doc.act("fonts", bar.doc.showFonts) }
            Platform.MenuItem { text: qsTr("Bold"); shortcut: "Ctrl+B"; enabled: bar.styled; onTriggered: bar.doc.act("bold", () => bar.doc.format("bold")) }
            Platform.MenuItem { text: qsTr("Italic"); shortcut: "Ctrl+I"; enabled: bar.styled; onTriggered: bar.doc.act("italic", () => bar.doc.format("italic")) }
            Platform.MenuItem { text: qsTr("Underline"); shortcut: "Ctrl+U"; enabled: bar.styled; onTriggered: bar.doc.act("underline", () => bar.doc.format("underline")) }
            // (A Mac has Outline before it: Qt Quick draws no outline.)
            Platform.MenuItem { id: highlightItem; text: qsTr("Highlight"); enabled: bar.styled; onTriggered: bar.doc.highlight() }
            Platform.MenuItem { text: qsTr("Styles…"); enabled: bar.styled; onTriggered: bar.doc.showStyles() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Bigger"); shortcut: "Ctrl++"; enabled: bar.styled; onTriggered: bar.doc.act("bigger", () => bar.doc.format("bigger")) }
            Platform.MenuItem { text: qsTr("Smaller"); shortcut: "Ctrl+-"; enabled: bar.styled; onTriggered: bar.doc.act("smaller", () => bar.doc.format("smaller")) }
            // (Kern, Ligatures and Baseline go in after this line: nest.)
            Platform.MenuSeparator { id: smallerRule }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Show Colors"); shortcut: "Ctrl+Shift+C"; enabled: bar.rich; onTriggered: bar.doc.act("colors", bar.doc.showColors) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Copy Style"); shortcut: "Ctrl+Alt+C"; enabled: bar.rich; onTriggered: bar.doc.act("copyStyle", bar.doc.editor.copyStyle) }
            Platform.MenuItem { text: qsTr("Paste Style"); shortcut: "Ctrl+Alt+V"; enabled: bar.styled; onTriggered: bar.doc.act("pasteStyle", bar.doc.editor.pasteStyle) }
        }
        Menu {
            id: textMenu
            title: qsTr("Text")
            Platform.MenuItem { text: qsTr("Align Left"); shortcut: "Ctrl+{"; enabled: bar.styled; onTriggered: bar.doc.act("left", () => bar.doc.format("left")) }
            Platform.MenuItem { text: qsTr("Center"); shortcut: "Ctrl+|"; enabled: bar.styled; onTriggered: bar.doc.act("center", () => bar.doc.format("center")) }
            Platform.MenuItem { text: qsTr("Justify"); enabled: bar.styled; onTriggered: bar.doc.format("justify") }
            Platform.MenuItem { text: qsTr("Align Right"); shortcut: "Ctrl+}"; enabled: bar.styled; onTriggered: bar.doc.act("right", () => bar.doc.format("right")) }
            // (Writing Direction goes in after this line: nest.)
            Platform.MenuSeparator { id: alignRule }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: bar.doc.ruled ? qsTr("Hide Ruler") : qsTr("Show Ruler"); shortcut: "Ctrl+R"; enabled: bar.rich; onTriggered: bar.doc.act("ruler", () => bar.doc.ruled = !bar.doc.ruled) }
            Platform.MenuItem { text: qsTr("Copy Ruler"); shortcut: "Meta+Ctrl+C"; enabled: bar.rich; onTriggered: bar.doc.act("copyRuler", bar.doc.editor.copyRuler) }
            Platform.MenuItem { text: qsTr("Paste Ruler"); shortcut: "Meta+Ctrl+V"; enabled: bar.styled; onTriggered: bar.doc.act("pasteRuler", bar.doc.editor.pasteRuler) }
            Platform.MenuItem { text: qsTr("Ruler Marker…"); enabled: bar.styled && bar.doc.ruled && bar.doc.editor.listMarker === ""; onTriggered: bar.doc.openRulerMarkerSheet("Left Tab Stop", 0) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Spacing…"); enabled: bar.styled; onTriggered: bar.doc.showSpacing() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.rich ? qsTr("Make Plain Text") : qsTr("Make Rich Text"); shortcut: "Ctrl+Shift+T"; enabled: !bar.locked; onTriggered: bar.doc.act("toggleRich", bar.doc.toggleRich) }
        Platform.MenuItem { text: bar.locked ? qsTr("Allow Editing") : qsTr("Prevent Editing"); onTriggered: bar.doc.toggleReadOnly() }
        Platform.MenuItem { text: bar.doc.paged ? qsTr("Wrap to Window") : qsTr("Wrap to Page"); shortcut: "Ctrl+Shift+W"; onTriggered: bar.doc.act("wrap", () => bar.doc.paged = !bar.doc.paged) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("List…"); enabled: bar.styled; onTriggered: bar.doc.showList() }
        Platform.MenuItem { text: qsTr("Table…"); enabled: bar.styled; onTriggered: bar.doc.showTable() }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Math Results")
            Platform.MenuItem { text: qsTr("Insert Results"); checkable: true; checked: Prefs.mathResults === "insert"; onTriggered: Prefs.mathResults = "insert" }
            Platform.MenuItem { text: qsTr("Suggest Results"); checkable: true; checked: Prefs.mathResults === "suggest"; onTriggered: Prefs.mathResults = "suggest" }
            Platform.MenuItem { text: qsTr("Off"); checkable: true; checked: Prefs.mathResults === "off"; onTriggered: Prefs.mathResults = "off" }
        }
    }
    // View, as a Mac's TextEdit has it between Format and Window. The
    // first row is there in Dark alone, as on a Mac: the paper dark as
    // the window is, or white (for every window, and kept).
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Use Dark Background for Windows"); visible: Look.dark; checkable: true; checked: Prefs.darkBackground; onTriggered: Prefs.darkBackground = !Prefs.darkBackground }
        Platform.MenuSeparator { visible: Look.dark }
        Platform.MenuItem { text: qsTr("Actual Size"); shortcut: "Ctrl+0"; onTriggered: bar.doc.act("actualSize", () => bar.doc.setZoom(1)) }
        Platform.MenuItem { text: qsTr("Zoom In"); shortcut: "Ctrl+Shift+."; enabled: bar.doc.zoomTo < 16; onTriggered: bar.doc.act("zoomIn", bar.doc.zoomIn) }
        Platform.MenuItem { text: qsTr("Zoom Out"); shortcut: "Ctrl+Shift+,"; enabled: bar.doc.zoomTo > 0.25; onTriggered: bar.doc.act("zoomOut", bar.doc.zoomOut) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.doc.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.doc.visibility === Window.FullScreen ? bar.doc.showNormal() : bar.doc.showFullScreen() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.doc.act("minimize", bar.doc.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.doc.toggleZoom() }
    }
}
