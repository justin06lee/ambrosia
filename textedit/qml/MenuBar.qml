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
                    text: modelData.name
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
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Export as PDF…"; onTriggered: bar.doc.exportPdf() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.doc.propertiesShown ? "Hide Properties" : "Show Properties"; shortcut: "Ctrl+Alt+P"; onTriggered: bar.doc.act("properties", bar.doc.showProperties) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; onTriggered: bar.doc.act("print", bar.doc.printOut) }
    }
    Menu {
        title: "Edit"
        Platform.MenuItem { text: "Undo"; shortcut: "Ctrl+Z"; enabled: bar.edit?.canUndo ?? false; onTriggered: bar.edit.undo() }
        Platform.MenuItem { text: "Redo"; shortcut: "Ctrl+Shift+Z"; enabled: bar.edit?.canRedo ?? false; onTriggered: bar.edit.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Cut"; shortcut: "Ctrl+X"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.doc.cut() }
        Platform.MenuItem { text: "Copy"; shortcut: "Ctrl+C"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.doc.copy() }
        Platform.MenuItem { text: "Paste"; shortcut: "Ctrl+V"; enabled: bar.doc.canPaste; onTriggered: bar.doc.paste() }
        Platform.MenuItem { text: "Paste and Match Style"; shortcut: "Ctrl+Alt+Shift+V"; enabled: bar.edit?.canPaste ?? false; onTriggered: bar.doc.act("pastePlain", bar.doc.pastePlain) }
        Platform.MenuItem { text: "Delete"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.edit.remove(bar.edit.selectionStart, bar.edit.selectionEnd) }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; onTriggered: bar.edit.selectAll() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Attach Files…"; shortcut: "Ctrl+Shift+A"; enabled: bar.doc.rich; onTriggered: bar.doc.act("attach", bar.doc.attach) }
        Platform.MenuItem { text: "Link…"; shortcut: "Ctrl+K"; enabled: bar.doc.rich; onTriggered: bar.doc.act("link", bar.doc.link) }
        Platform.MenuSeparator {}
        Menu {
            title: "Find"
            Platform.MenuItem { text: "Find…"; shortcut: "Ctrl+F"; onTriggered: bar.doc.act("find", () => bar.doc.find(false)) }
            Platform.MenuItem { text: "Find and Replace…"; shortcut: "Ctrl+Alt+F"; onTriggered: bar.doc.act("findReplace", () => bar.doc.find(true)) }
            Platform.MenuItem { text: "Find Next"; shortcut: "Ctrl+G"; onTriggered: bar.doc.act("findNext", () => bar.doc.findNext(1)) }
            Platform.MenuItem { text: "Find Previous"; shortcut: "Ctrl+Shift+G"; onTriggered: bar.doc.act("findPrevious", () => bar.doc.findNext(-1)) }
            Platform.MenuItem { text: "Use Selection for Find"; shortcut: "Ctrl+E"; enabled: (bar.edit?.selectedText ?? "") !== ""; onTriggered: bar.doc.act("useSelection", bar.doc.useSelection) }
            Platform.MenuItem { text: "Jump to Selection"; shortcut: "Ctrl+J"; onTriggered: bar.doc.act("jump", bar.doc.reveal) }
        }
        Menu {
            title: "Spelling and Grammar"
            Platform.MenuItem { text: "Check Document Now"; shortcut: "Ctrl+;"; onTriggered: bar.doc.act("checkSpelling", bar.doc.checkSpelling) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Check Spelling While Typing"; checkable: true; checked: Prefs.spelling; onTriggered: Prefs.spelling = !Prefs.spelling }
        }
        // For this window; what a new one starts with is in Settings.
        Menu {
            title: "Substitutions"
            Platform.MenuItem { text: "Smart Quotes"; checkable: true; checked: bar.doc.smartQuotes; onTriggered: bar.doc.smartQuotes = !bar.doc.smartQuotes }
            Platform.MenuItem { text: "Smart Dashes"; checkable: true; checked: bar.doc.smartDashes; onTriggered: bar.doc.smartDashes = !bar.doc.smartDashes }
        }
        Menu {
            title: "Transformations"
            Platform.MenuItem { text: "Make Upper Case"; onTriggered: bar.doc.transform("upper") }
            Platform.MenuItem { text: "Make Lower Case"; onTriggered: bar.doc.transform("lower") }
            Platform.MenuItem { text: "Capitalize"; onTriggered: bar.doc.transform("capitalize") }
        }
    }
    Menu {
        title: "Format"
        Menu {
            title: "Font"
            Platform.MenuItem { text: "Show Fonts"; shortcut: "Ctrl+T"; enabled: bar.rich; onTriggered: bar.doc.act("fonts", bar.doc.showFonts) }
            Platform.MenuItem { text: "Bold"; shortcut: "Ctrl+B"; enabled: bar.rich; onTriggered: bar.doc.act("bold", () => bar.doc.format("bold")) }
            Platform.MenuItem { text: "Italic"; shortcut: "Ctrl+I"; enabled: bar.rich; onTriggered: bar.doc.act("italic", () => bar.doc.format("italic")) }
            Platform.MenuItem { text: "Underline"; shortcut: "Ctrl+U"; enabled: bar.rich; onTriggered: bar.doc.act("underline", () => bar.doc.format("underline")) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Bigger"; shortcut: "Ctrl++"; enabled: bar.rich; onTriggered: bar.doc.act("bigger", () => bar.doc.format("bigger")) }
            Platform.MenuItem { text: "Smaller"; shortcut: "Ctrl+-"; enabled: bar.rich; onTriggered: bar.doc.act("smaller", () => bar.doc.format("smaller")) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Show Colors"; shortcut: "Ctrl+Shift+C"; enabled: bar.rich; onTriggered: bar.doc.act("colors", bar.doc.showColors) }
        }
        Menu {
            title: "Text"
            Platform.MenuItem { text: "Align Left"; shortcut: "Ctrl+{"; enabled: bar.rich; onTriggered: bar.doc.act("left", () => bar.doc.format("left")) }
            Platform.MenuItem { text: "Center"; shortcut: "Ctrl+|"; enabled: bar.rich; onTriggered: bar.doc.act("center", () => bar.doc.format("center")) }
            Platform.MenuItem { text: "Justify"; enabled: bar.rich; onTriggered: bar.doc.format("justify") }
            Platform.MenuItem { text: "Align Right"; shortcut: "Ctrl+}"; enabled: bar.rich; onTriggered: bar.doc.act("right", () => bar.doc.format("right")) }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.rich ? "Make Plain Text" : "Make Rich Text"; shortcut: "Ctrl+Shift+T"; onTriggered: bar.doc.act("toggleRich", bar.doc.toggleRich) }
        Platform.MenuItem { text: bar.doc.paged ? "Wrap to Window" : "Wrap to Page"; shortcut: "Ctrl+Shift+W"; onTriggered: bar.doc.act("wrap", () => bar.doc.paged = !bar.doc.paged) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Table…"; enabled: bar.rich; onTriggered: bar.doc.showTable() }
    }
    // A Mac's TextEdit has View between Format and Window; of what it holds
    // only full screen is here (the green light and ⌃⌘F do the same).
    Menu {
        title: "View"
        Platform.MenuItem { text: bar.doc.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.doc.visibility === Window.FullScreen ? bar.doc.showNormal() : bar.doc.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.doc.act("minimize", bar.doc.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.doc.toggleZoom() }
    }
}
