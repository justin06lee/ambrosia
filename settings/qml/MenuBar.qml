import QtQuick
import Qt.labs.platform as Platform
import Settings

// System Settings' menus, exported to Ambrosia's menu bar over DBusMenu
// with their shortcuts (Files' MenuBar.qml). Ctrl is Command here, as
// Ambrosia's Mac-first keyboard delivers it; the window's own shortcuts
// take the keys, and SettingsWindow.act runs each once.
Platform.MenuBar {
    id: bar

    required property var settings
    // The text field with the keyboard, for Edit's items (TextInput or TextEdit).
    readonly property var field: {
        const f = settings.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    readonly property bool secretField: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.settings.shellOpen = true
        onAboutToHide: bar.settings.shellOpen = false
        title: qsTr("System Settings")
        Platform.MenuItem { text: qsTr("About System Settings"); onTriggered: AboutPanel.show("System Settings", "org.ambrosia.settings") }
    }

    Platform.Menu {
        onAboutToShow: bar.settings.menusOpen += 1
        onAboutToHide: bar.settings.menusOpen = Math.max(0, bar.settings.menusOpen - 1)
        title: qsTr("Edit")
        Platform.MenuItem { text: qsTr("Undo"); shortcut: "Ctrl+Z"; enabled: bar.field !== null && Boolean(bar.field.canUndo); onTriggered: { if (bar.field && bar.field.canUndo) bar.field.undo(); } }
        Platform.MenuItem { text: qsTr("Redo"); shortcut: "Ctrl+Shift+Z"; enabled: bar.field !== null && Boolean(bar.field.canRedo); onTriggered: { if (bar.field && bar.field.canRedo) bar.field.redo(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: bar.field !== null && !bar.secretField && !bar.field.readOnly && String(bar.field.selectedText || "").length > 0; onTriggered: { if (bar.field && !bar.secretField && !bar.field.readOnly) bar.field.cut(); } }
        Platform.MenuItem { text: qsTr("Copy"); shortcut: "Ctrl+C"; enabled: bar.field !== null && !bar.secretField && String(bar.field.selectedText || "").length > 0; onTriggered: { if (bar.field && !bar.secretField) bar.field.copy(); } }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: bar.field !== null && !bar.field.readOnly && Boolean(bar.field.canPaste); onTriggered: { if (bar.field && !bar.field.readOnly) bar.field.paste(); } }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: bar.field !== null; onTriggered: { if (bar.field) bar.field.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find"); shortcut: "Ctrl+F"; onTriggered: bar.settings.act("find", bar.settings.findPane) }
    }
    Platform.Menu {
        id: viewMenu
        onAboutToShow: bar.settings.menusOpen += 1
        onAboutToHide: bar.settings.menusOpen = Math.max(0, bar.settings.menusOpen - 1)
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Back"); shortcut: "Ctrl+["; enabled: bar.settings.canGoBack; onTriggered: bar.settings.act("back", bar.settings.back) }
        Platform.MenuItem { text: qsTr("Forward"); shortcut: "Ctrl+]"; enabled: bar.settings.canGoForward; onTriggered: bar.settings.act("forward", bar.settings.forward) }
        Platform.MenuSeparator {}
        Instantiator {
            model: Panes.alphabetical
            delegate: Platform.MenuItem {
                required property var modelData
                text: String(modelData.name ?? "").replace(/&/g, "&&")
                checkable: true
                checked: bar.settings.sidebarPane === modelData.id
                onTriggered: bar.settings.choose(modelData.id)
            }
            onObjectAdded: (index, object) => viewMenu.insertItem(index + 3, object)
            onObjectRemoved: (index, object) => viewMenu.removeItem(object)
        }
    }
    Platform.Menu {
        onAboutToShow: bar.settings.menusOpen += 1
        onAboutToHide: bar.settings.menusOpen = Math.max(0, bar.settings.menusOpen - 1)
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.settings.act("minimize", bar.settings.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.settings.visibility === Window.Maximized ? bar.settings.showNormal() : bar.settings.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.settings.act("close", bar.settings.close) }
    }
}
