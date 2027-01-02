import QtQuick
import Qt.labs.platform as Platform
import ActivityMonitor
import "monitor.mjs" as Monitor

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the
// window's own shortcuts take the keys, and MonitorWindow.act runs each
// once.
Platform.MenuBar {
    id: bar

    required property var monitor

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.monitor.shellOpen = true
        onAboutToHide: bar.monitor.shellOpen = false
        title: qsTr("Activity Monitor")
        Platform.MenuItem { text: qsTr("About Activity Monitor"); onTriggered: About.show("Activity Monitor", "org.ambrosia.activitymonitor") }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.monitor.menusOpen += 1
        onAboutToHide: bar.monitor.menusOpen = Math.max(0, bar.monitor.menusOpen - 1)
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("Export Process List…"); shortcut: "Ctrl+S"; enabled: bar.monitor.rows.length > 0; onTriggered: bar.monitor.act("exportList", bar.monitor.exportProcessList) }
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.monitor.rows.length > 0; onTriggered: bar.monitor.act("print", bar.monitor.printProcessList) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.monitor.act("close", bar.monitor.close) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.monitor.activeFocusItem, bar.monitor.activeTextField())
        readonly property bool secret: bar.monitor.isSecretField(field)
        Platform.MenuItem { text: qsTr("Undo"); shortcut: "Ctrl+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo); onTriggered: { const f = bar.monitor.activeTextField(); if (f && f.canUndo) f.undo(); } }
        Platform.MenuItem { text: qsTr("Redo"); shortcut: "Ctrl+Shift+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo); onTriggered: { const f = bar.monitor.activeTextField(); if (f && f.canRedo) f.redo(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.monitor.activeTextField(); if (f && !bar.monitor.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0) : (bar.monitor.selected >= 0)
            onTriggered: {
                const f = bar.monitor.activeTextField();
                if (f !== null) {
                    if (!bar.monitor.isSecretField(f)) f.copy();
                } else {
                    bar.monitor.act("copy", bar.monitor.copy);
                }
            }
        }
        Platform.MenuItem { text: qsTr("Copy All Visible Processes"); enabled: bar.monitor.rows.length > 0; onTriggered: bar.monitor.copyAllRows() }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.monitor.activeTextField(); if (f && !f.readOnly) f.paste(); } }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            onTriggered: {
                const f = bar.monitor.activeTextField();
                if (f !== null) f.selectAll();
                else bar.monitor.act("selectAll", bar.monitor.selectAll);
            }
        }
    }
    Menu {
        id: viewMenu
        title: qsTr("View")
        // The tab's columns, each shown or not (the name always is).
        Menu {
            id: columnsMenu
            title: qsTr("Columns")
            Instantiator {
                model: bar.monitor.tab.columns
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: qsTr(String(modelData.title ?? "")).replace(/&/g, "&&")
                    checkable: true
                    checked: !bar.monitor.hiddenColumns.includes(bar.monitor.tabKey + "/" + modelData.key)
                    onTriggered: bar.monitor.toggleColumn(modelData.key)
                }
                onObjectAdded: (index, object) => columnsMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => columnsMenu.removeItem(object)
            }
        }
        Menu {
            title: qsTr("Update Frequency")
            Platform.MenuItem { text: qsTr("Very often (1 sec)"); checkable: true; checked: Sampler.interval === 1000; onTriggered: Sampler.interval = 1000 }
            Platform.MenuItem { text: qsTr("Often (2 sec)"); checkable: true; checked: Sampler.interval === 2000; onTriggered: Sampler.interval = 2000 }
            Platform.MenuItem { text: qsTr("Normally (5 sec)"); checkable: true; checked: Sampler.interval === 5000; onTriggered: Sampler.interval = 5000 }
        }
        Menu {
            title: qsTr("Dock Icon")
            Platform.MenuItem { text: qsTr("Show CPU Usage"); checkable: true; checked: bar.monitor.dockIconMode === "cpu-usage"; onTriggered: bar.monitor.setDockIconMode("cpu-usage") }
            Platform.MenuItem { text: qsTr("Show CPU History"); checkable: true; checked: bar.monitor.dockIconMode === "cpu-history"; onTriggered: bar.monitor.setDockIconMode("cpu-history") }
            Platform.MenuItem { text: qsTr("Show Network Usage"); checkable: true; checked: bar.monitor.dockIconMode === "network"; onTriggered: bar.monitor.setDockIconMode("network") }
            Platform.MenuItem { text: qsTr("Show Disk Activity"); checkable: true; checked: bar.monitor.dockIconMode === "disk"; onTriggered: bar.monitor.setDockIconMode("disk") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Show Application Icon"); checkable: true; checked: bar.monitor.dockIconMode === "icon"; onTriggered: bar.monitor.setDockIconMode("icon") }
        }
        Platform.MenuItem { text: qsTr("Refresh Now"); shortcut: "Ctrl+R"; onTriggered: bar.monitor.act("refresh", bar.monitor.refreshNow) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("All Processes"); checkable: true; checked: bar.monitor.category === "all"; onTriggered: bar.monitor.view("all") }
        Platform.MenuItem { text: qsTr("All Processes, Hierarchically"); checkable: true; checked: bar.monitor.category === "hierarchy"; onTriggered: bar.monitor.view("hierarchy") }
        Platform.MenuItem { text: qsTr("My Processes"); checkable: true; checked: bar.monitor.category === "mine"; onTriggered: bar.monitor.view("mine") }
        Platform.MenuItem { text: qsTr("System Processes"); checkable: true; checked: bar.monitor.category === "system"; onTriggered: bar.monitor.view("system") }
        Platform.MenuItem { text: qsTr("Other Users’ Processes"); checkable: true; checked: bar.monitor.category === "others"; onTriggered: bar.monitor.view("others") }
        Platform.MenuItem { text: qsTr("Active Processes"); checkable: true; checked: bar.monitor.category === "active"; onTriggered: bar.monitor.view("active") }
        Platform.MenuItem { text: qsTr("Inactive Processes"); checkable: true; checked: bar.monitor.category === "inactive"; onTriggered: bar.monitor.view("inactive") }
        Platform.MenuItem { text: qsTr("Windowed Processes"); checkable: true; checked: bar.monitor.category === "windowed"; onTriggered: bar.monitor.view("windowed") }
        Platform.MenuItem { text: qsTr("GPU Processes"); checkable: true; checked: bar.monitor.category === "gpu"; onTriggered: bar.monitor.view("gpu") }
        Platform.MenuItem { text: qsTr("Selected Processes"); checkable: true; checked: bar.monitor.category === "selected"; enabled: bar.monitor.selected >= 0 || bar.monitor.category === "selected"; onTriggered: bar.monitor.view("selected") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Filter Processes"); shortcut: "Ctrl+Alt+F"; onTriggered: bar.monitor.act("filter", bar.monitor.filter) }
        Platform.MenuItem { text: qsTr("Inspect Process"); shortcut: "Ctrl+I"; enabled: bar.monitor.selected >= 0; onTriggered: bar.monitor.act("inspect", bar.monitor.inspectSelected) }
        Platform.MenuItem { text: qsTr("Sample Process"); enabled: bar.monitor.selected >= 0; onTriggered: bar.monitor.act("sample", bar.monitor.sampleSelected) }
        Platform.MenuItem { text: qsTr("Run Spindump"); shortcut: "Ctrl+Alt+Shift+S"; onTriggered: bar.monitor.act("spindump", bar.monitor.runSpindump) }
        Platform.MenuItem { text: qsTr("Run System Diagnostics…"); onTriggered: bar.monitor.act("diagnostics", bar.monitor.runDiagnostics) }
        Menu {
            id: signalMenu
            title: qsTr("Send Signal to Process")
            enabled: bar.monitor.canQuit
            Instantiator {
                model: Monitor.signals
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: qsTr(String(modelData.name ?? "")).replace(/&/g, "&&")
                    enabled: bar.monitor.canQuit
                    onTriggered: bar.monitor.sendSignalToSelected(modelData.num, modelData.name)
                }
                onObjectAdded: (index, object) => signalMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => signalMenu.removeItem(object)
            }
        }
        Platform.MenuItem { text: qsTr("Quit Process"); shortcut: "Ctrl+Alt+Q"; enabled: bar.monitor.canQuit; onTriggered: bar.monitor.act("quitProcess", bar.monitor.quitSelected) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.monitor.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.monitor.visibility === Window.FullScreen ? bar.monitor.showNormal() : bar.monitor.showFullScreen() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.monitor.act("minimize", bar.monitor.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.monitor.toggleZoom() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Activity Monitor"); shortcut: "Ctrl+1"; onTriggered: App.activate(bar.monitor) }
        Platform.MenuItem { text: qsTr("CPU Usage"); shortcut: "Ctrl+2"; onTriggered: bar.monitor.act("cpuUsage", () => bar.monitor.cpuUsageRequested()) }
        Platform.MenuItem { text: qsTr("CPU History"); shortcut: "Ctrl+3"; onTriggered: bar.monitor.act("cpuHistory", () => bar.monitor.cpuHistoryRequested()) }
        Platform.MenuItem { text: qsTr("GPU History"); shortcut: "Ctrl+4"; onTriggered: bar.monitor.act("gpuHistory", () => bar.monitor.gpuHistoryRequested()) }
    }
}
