import QtQuick
import Qt.labs.platform as Platform
import Files

// Finder's menus, exported to Ambrosia's menu bar over DBusMenu with their
// shortcuts. Ctrl is Command here, as Ambrosia's Mac-first keyboard delivers
// it to apps (FinderWindow.keyPressed takes Super too). Each item runs
// through FinderWindow.act, which ignores a second call for the same key
// press (the window's own key handler sees it too).
Platform.MenuBar {
    id: bar

    required property var finder

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.finder.shellOpen = true
        onAboutToHide: bar.finder.shellOpen = false
        title: qsTr("Files")
        Platform.MenuItem { text: qsTr("About Files"); onTriggered: About.show("Files", "org.ambrosia.files") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.finder.act("settings", () => Preferences.show("Files", "SettingsWindow")) }
        Platform.MenuItem { text: qsTr("Archive Utility Settings…"); onTriggered: bar.finder.act("archiveSettings", () => Preferences.show("Files", "ArchiveSettingsWindow")) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Empty Trash…"); shortcut: "Ctrl+Shift+Backspace"; enabled: !FileOps.trashEmpty; onTriggered: bar.finder.act("emptyTrash", FileOps.emptyTrash) }
    }

    Platform.Menu {
        onAboutToShow: {
            bar.finder.menusOpen += 1;
            tagsMenu.common = bar.finder.hasSelection ? Tags.common(bar.finder.selectedUrls()) : [];
        }
        onAboutToHide: bar.finder.menusOpen = Math.max(0, bar.finder.menusOpen - 1)
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Files Window"); shortcut: "Ctrl+N"; onTriggered: bar.finder.act("new", () => App.openWindow(Prefs.newWindowUrl)) }
        Platform.MenuItem { text: qsTr("New Tab"); shortcut: "Ctrl+T"; onTriggered: bar.finder.act("newTab", () => bar.finder.newTab()) }
        Platform.MenuItem { text: qsTr("New Folder"); shortcut: "Ctrl+Shift+N"; enabled: bar.finder.local; onTriggered: bar.finder.act("newFolder", bar.finder.newFolder) }
        Platform.MenuItem {
            text: bar.finder.hasSelection
                ? (bar.finder.selectedCount === 1
                    ? qsTr("New Folder with Selection (1 Item)")
                    : qsTr("New Folder with Selection (%1 Items)").arg(bar.finder.selectedCount))
                : qsTr("New Folder with Selection")
            shortcut: "Meta+Ctrl+N"
            enabled: bar.finder.hasSelection && bar.finder.local && bar.finder.localItems && !bar.finder.inTrash
            onTriggered: bar.finder.act("newFolderWithSelection", bar.finder.newFolderWithSelection)
        }
        Platform.MenuItem {
            text: qsTr("New Smart Folder")
            shortcut: "Ctrl+Alt+N"
            enabled: !bar.finder.isPanel
            onTriggered: bar.finder.act("newSmartFolder", bar.finder.newSmartFolder)
        }
        Platform.MenuItem { text: qsTr("Open"); shortcut: "Ctrl+O"; enabled: bar.finder.hasSelection; onTriggered: bar.finder.act("open", bar.finder.openSelection) }
        Platform.MenuItem { text: qsTr("Open in New Tab"); enabled: bar.finder.selectedIsFolder && !bar.finder.isPanel; onTriggered: bar.finder.act("openInNewTab", bar.finder.openSelectionInNewTab) }
        // With tabs ⌘W closes the one in front, and the window has ⇧⌘W.
        Platform.MenuItem { text: bar.finder.tabs.length > 1 ? qsTr("Close Tab") : qsTr("Close Window"); shortcut: "Ctrl+W"; onTriggered: bar.finder.act("close", () => bar.finder.closeTab(bar.finder.tabAt)) }
        Platform.MenuItem { text: qsTr("Close Window"); shortcut: "Ctrl+Shift+W"; visible: bar.finder.tabs.length > 1; onTriggered: bar.finder.act("closeWindow", bar.finder.shut) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Get Info"); shortcut: "Ctrl+I"; onTriggered: bar.finder.act("info", bar.finder.getInfo) }
        Platform.MenuItem {
            text: bar.finder.selectedCount > 1 ? qsTr("Rename %1 Items…").arg(bar.finder.selectedCount) : qsTr("Rename")
            enabled: bar.finder.hasSelection && bar.finder.localItems
            onTriggered: bar.finder.act("rename", bar.finder.renameSelection)
        }
        Platform.MenuItem { text: qsTr("Duplicate"); shortcut: "Ctrl+D"; enabled: bar.finder.hasSelection && bar.finder.local; onTriggered: bar.finder.act("duplicate", bar.finder.duplicate) }
        Platform.MenuItem { text: qsTr("Make Alias"); shortcut: "Ctrl+L"; enabled: bar.finder.hasSelection && bar.finder.local && bar.finder.localItems; onTriggered: bar.finder.act("alias", bar.finder.makeAlias) }
        Platform.MenuItem { text: qsTr("Add to Sidebar"); shortcut: "Meta+Ctrl+T"; enabled: (bar.finder.selectedIsFolder || bar.finder.local) && !bar.finder.inTrash; onTriggered: bar.finder.act("addToSidebar", bar.finder.addToSidebar) }
        Platform.MenuItem { text: qsTr("Add to Dock"); enabled: (bar.finder.selectedIsFolder || bar.finder.local) && !bar.finder.inTrash; onTriggered: bar.finder.act("addToDock", bar.finder.addToDock) }
        Platform.MenuItem { text: qsTr("Show Original"); shortcut: "Ctrl+R"; enabled: bar.finder.selectedOriginal.toString() !== ""; onTriggered: bar.finder.act("showOriginal", bar.finder.showOriginal) }
        Platform.MenuItem {
            text: bar.finder.selectedCount === 1 ? qsTr("Compress “%1”").arg(String(bar.finder.model.nameAt(bar.finder.shownRow) ?? "").replace(/&/g, "&&")) : bar.finder.selectedCount > 1 ? qsTr("Compress %1 Items").arg(bar.finder.selectedCount) : qsTr("Compress")
            enabled: bar.finder.hasSelection && bar.finder.local && bar.finder.localItems
            onTriggered: bar.finder.act("compress", bar.finder.compress)
        }
        Platform.MenuItem {
            text: qsTr("Compress with Options…")
            enabled: bar.finder.hasSelection && bar.finder.local && !bar.finder.inTrash
            onTriggered: bar.finder.act("compressOptions", bar.finder.compressWithOptions)
        }
        Platform.MenuItem {
            text: bar.finder.selectedCount === 1 ? qsTr("Quick Look “%1”").arg(String(bar.finder.model.nameAt(bar.finder.shownRow) ?? "").replace(/&/g, "&&"))
                : bar.finder.selectedCount > 1 ? qsTr("Quick Look %1 Items").arg(bar.finder.selectedCount) : qsTr("Quick Look")
            shortcut: "Ctrl+Y"
            enabled: bar.finder.hasSelection
            onTriggered: bar.finder.act("look", bar.finder.toggleLook)
        }
        Platform.MenuItem {
            text: qsTr("Set Desktop Picture")
            enabled: bar.finder.selectedIsPicture
            onTriggered: bar.finder.setDesktopPictureSelection()
        }
        Platform.Menu {
            title: qsTr("Share")
            enabled: bar.finder.hasSelection && bar.finder.localItems && !bar.finder.inTrash
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.finder.hasSelection && bar.finder.localItems && !bar.finder.inTrash; onTriggered: bar.finder.shareSelection("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.finder.hasSelection && bar.finder.localItems && !bar.finder.inTrash; onTriggered: bar.finder.shareSelection("messages") }
            Platform.MenuItem { text: qsTr("Notes"); enabled: bar.finder.hasSelection && bar.finder.localItems && !bar.finder.inTrash; onTriggered: bar.finder.shareSelection("notes") }
        }
        Platform.MenuSeparator {}
        // In the Trash, the same key puts items back where they came from.
        Platform.MenuItem {
            text: bar.finder.inTrash ? qsTr("Put Back") : qsTr("Move to Trash")
            shortcut: "Ctrl+Backspace"
            enabled: bar.finder.hasSelection && !bar.finder.inApplications
            onTriggered: bar.finder.act("trash", bar.finder.trashSelection)
        }
        Platform.MenuItem {
            text: qsTr("Delete Immediately…")
            shortcut: "Ctrl+Alt+Backspace"
            enabled: bar.finder.hasSelection && !bar.finder.inApplications
            onTriggered: bar.finder.act("deleteImmediately", bar.finder.deleteImmediatelySelection)
        }
        Platform.MenuSeparator {}
        // Finder's row of tag colors, as a submenu of their names (the
        // shell's menus draw no icons). A tag every item selected has is
        // checked; choosing it takes it from all of them, or gives it to all.
        Platform.Menu {
            id: tagsMenu
            property var common: []
            title: qsTr("Tags")
            enabled: bar.finder.hasSelection && bar.finder.localItems
            onAboutToShow: common = Tags.common(bar.finder.selectedUrls())
            Instantiator {
                model: Tags.all
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: tagsMenu.common.indexOf(modelData.name) >= 0
                    onTriggered: bar.finder.act("tag " + modelData.name, () => Tags.toggle(bar.finder.selectedUrls(), modelData.name))
                }
                onObjectAdded: (index, object) => tagsMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => tagsMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find"); shortcut: "Ctrl+F"; onTriggered: bar.finder.act("find", bar.finder.openSearch) }
    }
    Platform.Menu {
        id: editMenu
        onAboutToShow: bar.finder.menusOpen += 1
        onAboutToHide: bar.finder.menusOpen = Math.max(0, bar.finder.menusOpen - 1)
        title: qsTr("Edit")
        readonly property var field: {
            const f = bar.finder.activeFocusItem;
            return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
        }
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field !== null ? qsTr("Undo") : String(FileOps.undoText ?? "").replace(/&/g, "&&")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : FileOps.canUndo
            onTriggered: editMenu.field !== null ? (editMenu.field.canUndo ? editMenu.field.undo() : undefined) : bar.finder.act("undo", FileOps.undo)
        }
        Platform.MenuItem {
            text: editMenu.field !== null ? qsTr("Redo") : String(FileOps.redoText ?? "").replace(/&/g, "&&")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : FileOps.canRedo
            onTriggered: editMenu.field !== null ? (editMenu.field.canRedo ? editMenu.field.redo() : undefined) : bar.finder.act("redo", FileOps.redo)
        }
        Platform.MenuSeparator {}
        // Finder cuts no files: only active non-secret text fields cut text.
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0
            onTriggered: { if (editMenu.field && !editMenu.secret && !editMenu.field.readOnly) editMenu.field.cut(); }
        }
        Platform.MenuItem {
            text: editMenu.field !== null
                ? qsTr("Copy")
                : (bar.finder.selectedCount === 1 ? "Copy “" + String(bar.finder.model.nameAt(bar.finder.current) ?? "").replace(/&/g, "&&") + "”"
                    : bar.finder.selectedCount > 1 ? "Copy " + bar.finder.selectedCount + " Items" : qsTr("Copy"))
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0) : bar.finder.hasSelection
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.secret) editMenu.field.copy();
                } else {
                    bar.finder.act("copy", bar.finder.copySelection);
                }
            }
        }
        Platform.MenuItem {
            text: bar.finder.selectedCount === 1 ? qsTr("Copy “%1” as Pathname").arg(String(bar.finder.model.nameAt(bar.finder.current) ?? "").replace(/&/g, "&&"))
                : bar.finder.selectedCount > 1 ? qsTr("Copy %1 Items as Pathnames").arg(bar.finder.selectedCount) : qsTr("Copy as Pathname")
            shortcut: "Ctrl+Alt+C"
            enabled: bar.finder.hasSelection
            onTriggered: bar.finder.act("copyPathnames", bar.finder.copyPathnames)
        }
        Platform.MenuItem {
            text: editMenu.field !== null
                ? qsTr("Paste")
                : (FileOps.clipboardCount === 1 ? qsTr("Paste Item") : FileOps.clipboardCount > 1 ? qsTr("Paste %1 Items").arg(FileOps.clipboardCount) : qsTr("Paste"))
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : (FileOps.clipboardCount > 0 && bar.finder.local)
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.field.readOnly) editMenu.field.paste();
                } else {
                    bar.finder.act("paste", () => bar.finder.paste(false));
                }
            }
        }
        // Finder shows this one in Paste's place while Option is down; a
        // menu over DBusMenu can't swap items, so it has its own.
        Platform.MenuItem {
            text: FileOps.clipboardCount > 1 ? qsTr("Move %1 Items Here").arg(FileOps.clipboardCount) : qsTr("Move Item Here")
            shortcut: "Ctrl+Alt+V"
            enabled: FileOps.clipboardCount > 0 && bar.finder.local
            onTriggered: bar.finder.act("moveHere", () => bar.finder.paste(true))
        }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.finder.act("all", bar.finder.selectAll)
        }
        Platform.MenuItem { text: qsTr("Deselect All"); shortcut: "Ctrl+Alt+A"; enabled: bar.finder.hasSelection; onTriggered: bar.finder.act("deselectAll", bar.finder.clearSelection) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Show Clipboard"); onTriggered: bar.finder.act("showClipboard", App.openClipboard) }
    }
    Platform.Menu {
        onAboutToShow: bar.finder.menusOpen += 1
        onAboutToHide: bar.finder.menusOpen = Math.max(0, bar.finder.menusOpen - 1)
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("as Icons"); shortcut: "Ctrl+1"; checkable: true; checked: bar.finder.view === "icon"; onTriggered: bar.finder.act("icons", () => bar.finder.view = "icon") }
        Platform.MenuItem { text: qsTr("as List"); shortcut: "Ctrl+2"; checkable: true; checked: bar.finder.view === "list"; onTriggered: bar.finder.act("list", () => bar.finder.view = "list") }
        Platform.MenuItem { text: qsTr("as Columns"); shortcut: "Ctrl+3"; checkable: true; checked: bar.finder.view === "column"; onTriggered: bar.finder.act("columns", () => bar.finder.view = "column") }
        Platform.MenuItem { text: qsTr("as Gallery"); shortcut: "Ctrl+4"; checkable: true; checked: bar.finder.view === "gallery"; onTriggered: bar.finder.act("gallery", () => bar.finder.view = "gallery") }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Use Groups")
            shortcut: "Meta+Ctrl+0"
            enabled: !bar.finder.searching
            checkable: true
            checked: bar.finder.model.groupBy !== "none"
            onTriggered: bar.finder.act("useGroups", bar.finder.toggleGroups)
        }
        Platform.Menu {
            title: qsTr("Group By")
            enabled: !bar.finder.searching
            Platform.MenuItem { text: qsTr("None"); checkable: true; checked: bar.finder.model.groupBy === "none"; onTriggered: bar.finder.act("groupNone", () => bar.finder.setGroupBy("none")) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Name"); checkable: true; checked: bar.finder.model.groupBy === "name"; onTriggered: bar.finder.act("groupName", () => bar.finder.setGroupBy("name")) }
            Platform.MenuItem { text: qsTr("Kind"); checkable: true; checked: bar.finder.model.groupBy === "kind"; onTriggered: bar.finder.act("groupKind", () => bar.finder.setGroupBy("kind")) }
            Platform.MenuItem { text: qsTr("Date Modified"); checkable: true; checked: bar.finder.model.groupBy === "date"; onTriggered: bar.finder.act("groupDate", () => bar.finder.setGroupBy("date")) }
            Platform.MenuItem { text: qsTr("Size"); checkable: true; checked: bar.finder.model.groupBy === "size"; onTriggered: bar.finder.act("groupSize", () => bar.finder.setGroupBy("size")) }
        }
        Platform.Menu {
            title: qsTr("Sort By")
            enabled: !bar.finder.searching
            Platform.MenuItem { text: qsTr("Name"); checkable: true; checked: bar.finder.model.sortColumn === "name"; onTriggered: bar.finder.act("sortName", () => bar.finder.sortBy("name")) }
            Platform.MenuItem { text: qsTr("Kind"); checkable: true; checked: bar.finder.model.sortColumn === "kind"; onTriggered: bar.finder.act("sortKind", () => bar.finder.sortBy("kind")) }
            Platform.MenuItem { text: qsTr("Date Modified"); checkable: true; checked: bar.finder.model.sortColumn === "date"; onTriggered: bar.finder.act("sortDate", () => bar.finder.sortBy("date")) }
            Platform.MenuItem { text: qsTr("Size"); checkable: true; checked: bar.finder.model.sortColumn === "size"; onTriggered: bar.finder.act("sortSize", () => bar.finder.sortBy("size")) }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.finder.previewEnabledForView ? qsTr("Hide Preview") : qsTr("Show Preview")
            shortcut: "Ctrl+Shift+P"
            onTriggered: bar.finder.act("preview", bar.finder.togglePreview)
        }
        Platform.MenuItem { text: Prefs.sidebar ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); shortcut: "Meta+Ctrl+S"; onTriggered: bar.finder.act("sidebar", () => Prefs.sidebar = !Prefs.sidebar) }
        Platform.MenuItem { text: Prefs.pathBar ? qsTr("Hide Path Bar") : qsTr("Show Path Bar"); shortcut: "Ctrl+Alt+P"; onTriggered: bar.finder.act("pathBar", () => Prefs.pathBar = !Prefs.pathBar) }
        Platform.MenuItem { text: Prefs.statusBar ? qsTr("Hide Status Bar") : qsTr("Show Status Bar"); shortcut: "Ctrl+/"; onTriggered: bar.finder.act("statusBar", () => Prefs.statusBar = !Prefs.statusBar) }
        Platform.MenuItem { text: bar.finder.tabBarShown ? qsTr("Hide Tab Bar") : qsTr("Show Tab Bar"); shortcut: "Ctrl+Shift+T"; enabled: bar.finder.tabs.length < 2; onTriggered: bar.finder.act("tabBar", () => bar.finder.tabBarAlways = !bar.finder.tabBarAlways) }
        Platform.MenuItem { text: bar.finder.tabOverviewOpen ? qsTr("Exit Tab Overview") : qsTr("Show All Tabs"); shortcut: "Ctrl+Shift+\\"; enabled: !bar.finder.isPanel; onTriggered: bar.finder.act("tabOverview", bar.finder.toggleTabOverview) }
        Platform.MenuItem { text: bar.finder.model.showHidden ? qsTr("Hide Hidden Files") : qsTr("Show Hidden Files"); shortcut: "Ctrl+Shift+."; onTriggered: bar.finder.act("hidden", () => bar.finder.model.showHidden = !bar.finder.model.showHidden) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.finder.viewOptionsOpen ? qsTr("Hide View Options") : qsTr("Show View Options"); shortcut: "Ctrl+J"; onTriggered: bar.finder.act("viewOptions", bar.finder.toggleViewOptions) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.finder.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.finder.visibility === Window.FullScreen ? bar.finder.showNormal() : bar.finder.showFullScreen() }
    }
    Platform.Menu {
        onAboutToShow: bar.finder.menusOpen += 1
        onAboutToHide: bar.finder.menusOpen = Math.max(0, bar.finder.menusOpen - 1)
        title: qsTr("Go")
        Platform.MenuItem { text: qsTr("Back"); shortcut: "Ctrl+["; enabled: bar.finder.canGoBack; onTriggered: bar.finder.act("back", bar.finder.back) }
        Platform.MenuItem { text: qsTr("Forward"); shortcut: "Ctrl+]"; enabled: bar.finder.canGoForward; onTriggered: bar.finder.act("forward", bar.finder.forward) }
        Platform.MenuItem { text: qsTr("Enclosing Folder"); shortcut: "Ctrl+Up"; onTriggered: bar.finder.act("up", bar.finder.up) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Recents"); shortcut: "Ctrl+Shift+F"; onTriggered: bar.finder.act("recents", () => bar.finder.goPlace("recents")) }
        Platform.MenuItem { text: qsTr("Documents"); shortcut: "Ctrl+Shift+O"; onTriggered: bar.finder.act("documents", () => bar.finder.goPlace("documents")) }
        Platform.MenuItem { text: qsTr("Desktop"); shortcut: "Ctrl+Shift+D"; onTriggered: bar.finder.act("desktop", () => bar.finder.goPlace("desktop")) }
        Platform.MenuItem { text: qsTr("Downloads"); shortcut: "Ctrl+Alt+L"; onTriggered: bar.finder.act("downloads", () => bar.finder.goPlace("downloads")) }
        Platform.MenuItem { text: qsTr("Home"); shortcut: "Ctrl+Shift+H"; onTriggered: bar.finder.act("home", () => bar.finder.goPlace("home")) }
        Platform.MenuItem { text: qsTr("Computer"); shortcut: "Ctrl+Shift+C"; onTriggered: bar.finder.act("computer", () => bar.finder.goPlace("computer")) }
        Platform.MenuItem { text: qsTr("Network"); shortcut: "Ctrl+Shift+K"; onTriggered: bar.finder.act("network", () => bar.finder.goPlace("network")) }
        Platform.MenuItem { text: qsTr("iCloud Drive"); shortcut: "Ctrl+Shift+I"; onTriggered: bar.finder.act("icloud", () => bar.finder.goPlace("icloud")) }
        Platform.MenuItem { text: qsTr("Applications"); shortcut: "Ctrl+Shift+A"; onTriggered: bar.finder.act("applications", () => bar.finder.goPlace("applications")) }
        Platform.MenuItem { text: qsTr("Trash"); onTriggered: bar.finder.act("trash", () => bar.finder.goPlace("trash")) }
        Platform.MenuSeparator {}
        Platform.Menu {
            id: recentFoldersMenu
            title: qsTr("Recent Folders")
            Instantiator {
                model: Prefs.recentFolders
                delegate: Platform.MenuItem {
                    required property string modelData
                    text: String(Prefs.recentFolderLabel(modelData) ?? "").replace(/&/g, "&&")
                    onTriggered: bar.finder.act("recentFolder", () => bar.finder.go(modelData))
                }
                onObjectAdded: (index, object) => recentFoldersMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => recentFoldersMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: Prefs.recentFolders.length > 0 }
            Platform.MenuItem {
                text: qsTr("Clear Menu")
                enabled: Prefs.recentFolders.length > 0
                onTriggered: bar.finder.act("clearRecentFolders", Prefs.clearRecentFolders)
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Go to Folder…"); shortcut: "Ctrl+Shift+G"; onTriggered: bar.finder.act("goToFolder", bar.finder.openGoTo) }
        Platform.MenuItem { text: qsTr("Connect to Server…"); shortcut: "Ctrl+K"; onTriggered: bar.finder.act("connectToServer", bar.finder.openConnect) }
    }
    Platform.Menu {
        onAboutToShow: bar.finder.menusOpen += 1
        onAboutToHide: bar.finder.menusOpen = Math.max(0, bar.finder.menusOpen - 1)
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.finder.act("minimize", bar.finder.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.finder.visibility === Window.Maximized ? bar.finder.showNormal() : bar.finder.showMaximized() }
        Platform.MenuSeparator {}
        // Named as a Mac's (⌃⇧⇥ and ⌃⇥: the bar shows an app's Meta as ⌃);
        // the keys themselves, and ⇧⌘[ and ⇧⌘], are FinderWindow's.
        Platform.MenuItem { text: qsTr("Show Previous Tab"); shortcut: "Meta+Shift+Tab"; enabled: bar.finder.tabs.length > 1; onTriggered: bar.finder.act("previousTab", () => bar.finder.stepTab(-1)) }
        Platform.MenuItem { text: qsTr("Show Next Tab"); shortcut: "Meta+Tab"; enabled: bar.finder.tabs.length > 1; onTriggered: bar.finder.act("nextTab", () => bar.finder.stepTab(1)) }
        Platform.MenuItem { text: qsTr("Move Tab to New Window"); enabled: bar.finder.tabs.length > 1; onTriggered: bar.finder.tabToWindow(bar.finder.tabAt) }
        Platform.MenuItem { text: qsTr("Merge All Windows"); enabled: App.windowCount > 1; onTriggered: bar.finder.mergeAllWindows() }
    }
}
