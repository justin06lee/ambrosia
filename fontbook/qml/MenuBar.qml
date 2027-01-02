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
        title: qsTr("Font Book")
        Platform.MenuItem { text: qsTr("About Font Book"); onTriggered: About.show("Font Book", "org.ambrosia.fontbook") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: Preferences.show("FontBook", "SettingsWindow") }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.book.menusOpen += 1
        onAboutToHide: bar.book.menusOpen = Math.max(0, bar.book.menusOpen - 1)
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Collection"); shortcut: "Ctrl+N"; onTriggered: bar.book.act("newCollection", bar.book.newCollection) }
        Platform.MenuItem { text: qsTr("New Smart Collection…"); shortcut: "Ctrl+Alt+N"; onTriggered: bar.book.act("newSmartCollection", bar.book.newSmartCollection) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: Prefs.installLocation === "system" ? qsTr("Add Fonts to Computer…") : qsTr("Add Fonts to Current User…"); shortcut: "Ctrl+O"; onTriggered: bar.book.act("add", bar.book.addFonts) }
        Platform.MenuItem { text: qsTr("Export Fonts…"); shortcut: "Ctrl+Shift+E"; enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.act("exportFonts", bar.book.exportSelected) }
        Platform.MenuItem { text: qsTr("Validate Selection"); enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.validateSelected() }
        Platform.MenuItem { text: qsTr("Resolve Duplicates…"); enabled: bar.book.hasDuplicates; onTriggered: bar.book.showDuplicates() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Show in Files"); shortcut: "Ctrl+R"; enabled: bar.book.infoFamily !== null; onTriggered: bar.book.act("reveal", bar.book.revealSelected) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.book.infoFamily !== null || bar.book.listedFamilies.length > 0; onTriggered: bar.book.act("print", bar.book.printCurrent) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.book.act("close", bar.book.close) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.book.activeFocusItem, bar.book.activeTextField())
        readonly property bool secret: bar.book.isSecretField(field)
        Platform.MenuItem {
            text: editMenu.field === null && bar.book.undoFontActionLabel !== "" ? qsTr("Undo %1").arg(bar.book.undoFontActionLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.book.canUndoFontAction
            onTriggered: {
                const f = bar.book.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.book.act("undo", bar.book.undoFontAction);
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.book.redoFontActionLabel !== "" ? qsTr("Redo %1").arg(bar.book.redoFontActionLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.book.canRedoFontAction
            onTriggered: {
                const f = bar.book.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.book.act("redo", bar.book.redoFontAction);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.book.activeTextField(); if (f && !bar.book.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: qsTr("Copy")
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
        Platform.MenuItem { text: qsTr("Copy Sample Text"); shortcut: "Ctrl+Shift+C"; enabled: bar.book.hasSampleText; onTriggered: bar.book.act("copySample", bar.book.copySampleText) }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.book.activeTextField(); if (f && !f.readOnly) f.paste(); } }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.book.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.book.selectedDisabled ? qsTr("Activate") : qsTr("Deactivate")
            shortcut: "Ctrl+Shift+D"
            enabled: bar.book.canToggleActive
            onTriggered: bar.book.act("toggleActive", bar.book.toggleSelectedActive)
        }
        Platform.MenuItem { text: qsTr("Remove"); enabled: bar.book.canRemove; onTriggered: bar.book.removeSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Search"); shortcut: "Ctrl+F"; onTriggered: bar.book.act("search", bar.book.find) }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Back"); shortcut: "Ctrl+["; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("back", bar.book.back) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("View as Grid"); shortcut: "Ctrl+1"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "grid"; onTriggered: bar.book.act("grid", () => bar.book.setView("grid")) }
        Platform.MenuItem { text: qsTr("View as Samples"); shortcut: "Ctrl+2"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "samples"; onTriggered: bar.book.act("samples", () => bar.book.setView("samples")) }
        Platform.MenuItem { text: qsTr("View as List"); shortcut: "Ctrl+3"; checkable: true; checked: bar.book.opened === "" && bar.book.view === "list"; onTriggered: bar.book.act("list", () => bar.book.setView("list")) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Increase Font Size"); shortcut: "Ctrl++"; onTriggered: bar.book.act("larger", () => bar.book.setSize(bar.book.size + 0.1)) }
        Platform.MenuItem { text: qsTr("Decrease Font Size"); shortcut: "Ctrl+-"; onTriggered: bar.book.act("smaller", () => bar.book.setSize(bar.book.size - 0.1)) }
        Platform.MenuItem { text: qsTr("Actual Size"); shortcut: "Ctrl+0"; onTriggered: bar.book.act("actualSize", () => bar.book.setSize(({ grid: 0.5, samples: 0.46, list: 0, page: 0.34 })[bar.book.sizeKey] ?? 0.5)) }
        Platform.MenuItem { text: qsTr("Reset Sample Text"); enabled: bar.book.customSample !== ""; onTriggered: bar.book.customSample = "" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Next Typeface"); shortcut: "Ctrl+Alt+Right"; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("nextFace", () => bar.book.step(1)) }
        Platform.MenuItem { text: qsTr("Previous Typeface"); shortcut: "Ctrl+Alt+Left"; enabled: bar.book.opened !== ""; onTriggered: bar.book.act("prevFace", () => bar.book.step(-1)) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.book.infoShown ? qsTr("Hide Info Pane") : qsTr("Show Info Pane"); shortcut: "Ctrl+I"; onTriggered: bar.book.act("info", () => bar.book.infoShown = !bar.book.infoShown) }
        Platform.MenuItem { text: bar.book.filterShown ? qsTr("Hide Filter Bar") : qsTr("Show Filter Bar"); shortcut: "Ctrl+Alt+F"; onTriggered: bar.book.act("filterBar", () => bar.book.filterShown = !bar.book.filterShown) }
        Platform.MenuItem { text: bar.book.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); shortcut: "Ctrl+Alt+S"; onTriggered: bar.book.act("sidebar", () => bar.book.sidebarShown = !bar.book.sidebarShown) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.book.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.book.visibility === Window.FullScreen ? bar.book.showNormal() : bar.book.showFullScreen() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.book.act("minimize", bar.book.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.book.toggleZoom() }
    }
}
