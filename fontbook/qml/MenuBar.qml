import QtQuick
import Qt.labs.platform as Platform
import FontBook

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the
// window's own shortcuts take the keys, and FontBookWindow.act runs each
// once.
Platform.MenuBar {
    id: bar

    required property var book

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.book.shellOpen = true
        onAboutToHide: bar.book.shellOpen = false
        title: "Font Book"
        Platform.MenuItem { text: "About Font Book"; onTriggered: About.show("Font Book", "org.ambrosia.fontbook") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: Preferences.show("FontBook", "SettingsWindow") }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.book.menusOpen += 1
        onAboutToHide: bar.book.menusOpen = Math.max(0, bar.book.menusOpen - 1)
    }

    Menu {
        title: "File"
        Platform.MenuItem { text: "New Collection"; shortcut: "Ctrl+N"; onTriggered: bar.book.act("newCollection", bar.book.newCollection) }
        Platform.MenuItem { text: "New Smart Collection…"; shortcut: "Ctrl+Alt+N"; onTriggered: bar.book.act("newSmartCollection", bar.book.newSmartCollection) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: Prefs.installLocation === "system" ? "Add Fonts to Computer…" : "Add Fonts to Current User…"; shortcut: "Ctrl+O"; onTriggered: bar.book.act("add", bar.book.addFonts) }
        Platform.MenuItem { text: "Export Fonts…"; shortcut: "Ctrl+Shift+E"; enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.act("exportFonts", bar.book.exportSelected) }
        Platform.MenuItem { text: "Validate Selection"; enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.validateSelected() }
        Platform.MenuItem { text: "Resolve Duplicates…"; enabled: bar.book.hasDuplicates; onTriggered: bar.book.showDuplicates() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Show in Files"; shortcut: "Ctrl+R"; enabled: bar.book.infoFamily !== null; onTriggered: bar.book.act("reveal", bar.book.revealSelected) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.act("print", bar.book.printCurrent) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: bar.book.act("close", bar.book.close) }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: (bar.book.activeFocusItem, bar.book.activeTextField())
        readonly property bool secret: bar.book.isSecretField(field)
        Platform.MenuItem {
            text: editMenu.field === null && bar.book.undoFontActionLabel !== "" ? ("Undo " + bar.book.undoFontActionLabel) : "Undo"
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.book.canUndoFontAction
            onTriggered: {
                const f = bar.book.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.book.act("undo", bar.book.undoFontAction);
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.book.redoFontActionLabel !== "" ? ("Redo " + bar.book.redoFontActionLabel) : "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.book.canRedoFontAction
            onTriggered: {
                const f = bar.book.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.book.act("redo", bar.book.redoFontAction);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Cut"; shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.book.activeTextField(); if (f && !bar.book.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0) : (bar.book.infoFamily !== null)
            onTriggered: {
                const f = bar.book.activeTextField();
                if (f !== null) {
                    if (!bar.book.isSecretField(f)) f.copy();
                } else {
                    bar.book.act("copy", bar.book.copySelected);
                }
            }
        }
        Platform.MenuItem { text: "Copy Sample Text"; shortcut: "Ctrl+Shift+C"; enabled: bar.book.hasSampleText; onTriggered: bar.book.act("copySample", bar.book.copySampleText) }
        Platform.MenuItem { text: "Paste"; shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.book.activeTextField(); if (f && !f.readOnly) f.paste(); } }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.book.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.book.selectedDisabled ? "Activate" : "Deactivate"
            shortcut: "Ctrl+Shift+D"
            enabled: bar.book.canToggleActive
            onTriggered: bar.book.act("toggleActive", bar.book.toggleSelectedActive)
        }
        Platform.MenuItem { text: "Remove"; enabled: bar.book.canRemove; onTriggered: bar.book.removeSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Search"; shortcut: "Ctrl+F"; onTriggered: bar.book.act("search", bar.book.find) }
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: "Back"; shortcut: "Ctrl+["; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("back", bar.book.back) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "View as Grid"; shortcut: "Ctrl+1"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "grid"; onTriggered: bar.book.act("grid", () => bar.book.setView("grid")) }
        Platform.MenuItem { text: "View as Samples"; shortcut: "Ctrl+2"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "samples"; onTriggered: bar.book.act("samples", () => bar.book.setView("samples")) }
        Platform.MenuItem { text: "View as List"; shortcut: "Ctrl+3"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "list"; onTriggered: bar.book.act("list", () => bar.book.setView("list")) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Increase Font Size"; shortcut: "Ctrl++"; onTriggered: bar.book.act("larger", () => bar.book.setSize(bar.book.size + 0.1)) }
        Platform.MenuItem { text: "Decrease Font Size"; shortcut: "Ctrl+-"; onTriggered: bar.book.act("smaller", () => bar.book.setSize(bar.book.size - 0.1)) }
        Platform.MenuItem { text: "Actual Size"; shortcut: "Ctrl+0"; onTriggered: bar.book.act("actualSize", () => bar.book.setSize(({ grid: 0.5, samples: 0.46, list: 0, page: 0.34 })[bar.book.sizeKey] ?? 0.5)) }
        Platform.MenuItem { text: "Reset Sample Text"; enabled: bar.book.customSample !== ""; onTriggered: bar.book.customSample = "" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Next Typeface"; shortcut: "Ctrl+Alt+Right"; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("nextFace", () => bar.book.step(1)) }
        Platform.MenuItem { text: "Previous Typeface"; shortcut: "Ctrl+Alt+Left"; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("prevFace", () => bar.book.step(-1)) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.book.infoShown ? "Hide Info Pane" : "Show Info Pane"; shortcut: "Ctrl+I"; onTriggered: bar.book.act("info", () => bar.book.infoShown = !bar.book.infoShown) }
        Platform.MenuItem { text: bar.book.filterShown ? "Hide Filter Bar" : "Show Filter Bar"; shortcut: "Ctrl+Alt+F"; onTriggered: bar.book.act("filterBar", () => bar.book.filterShown = !bar.book.filterShown) }
        Platform.MenuItem { text: bar.book.sidebarShown ? "Hide Sidebar" : "Show Sidebar"; shortcut: "Ctrl+Alt+S"; onTriggered: bar.book.act("sidebar", () => bar.book.sidebarShown = !bar.book.sidebarShown) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.book.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.book.visibility === Window.FullScreen ? bar.book.showNormal() : bar.book.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.book.act("minimize", bar.book.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.book.toggleZoom() }
    }
}
