import QtQuick
import Qt.labs.platform as Platform
import Photos

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Calendar's MenuBar.qml): a Mac's Photos' rows (read
// from its menus' file), those with something behind them here. Ctrl is
// Command here; the window's own shortcuts take the keys (Shortcuts.qml),
// and its act runs each once.
Platform.MenuBar {
    id: bar

    required property var photos
    readonly property int some: photos.targetCount
    readonly property var field: photos.field
    // (Photo is said as what is chosen is: Video, or Item for both.)
    function count(one, many) {
        return photos.named(some <= 1 ? one : many.replace("%", some));
    }

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.photos.shellOpen = true
        onAboutToHide: bar.photos.shellOpen = false
        title: qsTr("Photos")
        Platform.MenuItem { text: qsTr("About Photos"); onTriggered: About.show("Photos", "org.ambrosia.photos") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.photos.act("settings", bar.photos.showSettings) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.photos.menusOpen += 1
        onAboutToHide: bar.photos.menusOpen = Math.max(0, bar.photos.menusOpen - 1)
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem {
            text: bar.some > 0 && !bar.photos.viewing ? (bar.some === 1 ? qsTr("New Album with Selection (1 Photo)") : qsTr("New Album with Selection (%1 Photos)").arg(bar.some)) : qsTr("New Album")
            shortcut: "Ctrl+N"
            onTriggered: bar.photos.act("new", bar.photos.newAlbum)
        }
        Platform.MenuItem {
            text: qsTr("New Smart Album…")
            shortcut: "Ctrl+Alt+N"
            onTriggered: bar.photos.act("newSmartAlbum", bar.photos.newSmartAlbum)
        }
        Platform.MenuItem {
            text: qsTr("New Folder")
            shortcut: "Ctrl+Shift+N"
            onTriggered: bar.photos.act("newAlbumFolder", bar.photos.newAlbumFolder)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Import…"); shortcut: "Ctrl+Shift+I"; onTriggered: bar.photos.act("import", bar.photos.importFiles) }
        Platform.MenuItem { text: qsTr("Choose Library…"); onTriggered: bar.photos.act("chooseLibrary", bar.photos.openLibraryChooser) }
        Platform.MenuItem {
            text: bar.some === 0 ? qsTr("Export…") : (bar.some === 1 ? qsTr("Export 1 Photo…") : qsTr("Export %1 Photos…").arg(bar.some))
            shortcut: "Ctrl+Shift+E"
            enabled: bar.some > 0
            onTriggered: bar.photos.act("export", bar.photos.exportPicked)
        }
        Platform.MenuItem {
            text: bar.some === 0 ? qsTr("Export Unmodified Original…") : (bar.some === 1 ? qsTr("Export Unmodified Original for 1 Photo…") : qsTr("Export Unmodified Original for %1 Photos…").arg(bar.some))
            enabled: bar.some > 0
            onTriggered: bar.photos.act("exportOriginal", bar.photos.exportOriginals)
        }
        Platform.MenuItem { text: qsTr("Play Slideshow"); enabled: bar.photos.canPlay; onTriggered: bar.photos.playSlideshow() }
        Platform.MenuItem { text: qsTr("Slideshow Settings…"); enabled: bar.photos.canPlay; onTriggered: bar.photos.openSlideshowAuthor() }
        Platform.MenuItem { text: qsTr("Export Slideshow…"); enabled: bar.photos.canPlay; onTriggered: bar.photos.act("exportSlideshow", bar.photos.exportSlideshow) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Show in Files"); enabled: bar.some > 0; onTriggered: bar.photos.reveal() }
        Platform.MenuItem { text: qsTr("Set Desktop Picture"); enabled: bar.some === 1 && !bar.photos.filmOpen; onTriggered: bar.photos.setDesktopPicture() }
        Menu {
            title: qsTr("Share")
            enabled: bar.some > 0
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.some > 0; onTriggered: bar.photos.sharePicked("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.some > 0; onTriggered: bar.photos.sharePicked("messages") }
            Platform.MenuItem { text: qsTr("Notes"); enabled: bar.some > 0; onTriggered: bar.photos.sharePicked("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.some > 0; onTriggered: bar.photos.act("print", bar.photos.printPicked) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.photos.act("close", bar.photos.closeFront) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        // In a field, its words; elsewhere the chosen pictures.
        Platform.MenuItem {
            text: bar.field === null && bar.photos.undoPhotoActionLabel !== "" ? qsTr("Undo %1").arg(bar.photos.undoPhotoActionLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canUndo) : bar.photos.canUndoPhotoAction
            onTriggered: {
                if (bar.field !== null) { if (!bar.field.readOnly && bar.field.canUndo) bar.field.undo(); }
                else bar.photos.act("undo", bar.photos.undoPhotoAction);
            }
        }
        Platform.MenuItem {
            text: bar.field === null && bar.photos.redoPhotoActionLabel !== "" ? qsTr("Redo %1").arg(bar.photos.redoPhotoActionLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: bar.field !== null ? (!bar.field.readOnly && bar.field.canRedo) : bar.photos.canRedoPhotoAction
            onTriggered: {
                if (bar.field !== null) { if (!bar.field.readOnly && bar.field.canRedo) bar.field.redo(); }
                else bar.photos.act("redo", bar.photos.redoPhotoAction);
            }
        }
        Platform.MenuSeparator {}
        readonly property bool secretField: !!(bar.field && (bar.field.echoMode === TextInput.Password || bar.field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: bar.field !== null && !editMenu.secretField && !bar.field.readOnly && bar.field.selectedText !== ""; onTriggered: { if (!editMenu.secretField && !bar.field.readOnly) bar.field.cut(); } }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: bar.field !== null ? (!editMenu.secretField && bar.field.selectedText !== "") : bar.some > 0
            onTriggered: bar.field !== null ? (!editMenu.secretField ? bar.field.copy() : undefined) : bar.photos.act("copy", bar.photos.copyPicked)
        }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: bar.field !== null && !bar.field.readOnly && Boolean(bar.field.canPaste); onTriggered: { if (!bar.field.readOnly) bar.field.paste(); } }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: bar.field !== null || (!bar.photos.viewing && !bar.photos.cards)
            onTriggered: bar.field !== null ? bar.field.selectAll() : bar.photos.act("all", bar.photos.pickAll)
        }
        Platform.MenuItem {
            text: qsTr("Deselect All")
            shortcut: "Ctrl+Alt+A"
            enabled: bar.field === null && bar.photos.pickedCount > 0 && !bar.photos.viewing
            onTriggered: bar.photos.act("none", bar.photos.clearPicked)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Search"); shortcut: "Ctrl+F"; onTriggered: bar.photos.act("search", bar.photos.search) }
    }
    Menu {
        title: qsTr("Image")
        Platform.MenuItem { text: qsTr("Rotate Left"); shortcut: "Ctrl+R"; enabled: bar.some > 0; onTriggered: bar.photos.act("left", () => bar.photos.rotate(true)) }
        Platform.MenuItem { text: qsTr("Rotate Right"); shortcut: "Ctrl+Alt+R"; enabled: bar.some > 0; onTriggered: bar.photos.act("right", () => bar.photos.rotate(false)) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Auto Enhance"); shortcut: "Ctrl+E"; enabled: bar.some > 0; onTriggered: bar.photos.act("autoEnhance", bar.photos.autoEnhancePicked) }
        Platform.MenuItem { text: qsTr("Edit Photo"); shortcut: "Ctrl+Return"; enabled: bar.some > 0; onTriggered: bar.photos.act("editPhoto", bar.photos.toggleEditMode) }
        Platform.MenuItem { text: qsTr("Copy Adjustments"); shortcut: "Ctrl+Shift+C"; enabled: bar.some > 0; onTriggered: bar.photos.act("copyAdj", bar.photos.copyAdjustments) }
        Platform.MenuItem { text: qsTr("Paste Adjustments"); shortcut: "Ctrl+Shift+V"; enabled: bar.some > 0 && bar.photos.copiedAdjustments !== null; onTriggered: bar.photos.act("pasteAdj", bar.photos.pasteAdjustments) }
        Platform.MenuItem { text: qsTr("Revert to Original"); enabled: bar.some > 0; onTriggered: bar.photos.revertEditsPicked() }
        Platform.MenuItem {
            text: bar.some === 0 ? qsTr("Duplicate Photo") : (bar.some === 1 ? qsTr("Duplicate 1 Photo") : qsTr("Duplicate %1 Photos").arg(bar.some))
            shortcut: "Ctrl+D"
            enabled: bar.some > 0
            onTriggered: bar.photos.act("duplicate", bar.photos.duplicatePicked)
        }
        Platform.MenuItem {
            text: qsTr("Copy Subject")
            enabled: bar.some === 1 && !bar.photos.filmOpen
            onTriggered: bar.photos.copySubjectPicked()
        }
        Platform.MenuItem {
            text: qsTr("Copy Live Text")
            enabled: bar.some === 1 && !bar.photos.filmOpen
            onTriggered: bar.photos.copyLiveTextPicked()
        }
        Platform.MenuItem { text: qsTr("Adjust Date and Time…"); enabled: bar.some > 0; onTriggered: bar.photos.act("adjustDateTime", bar.photos.openAdjustDateTime) }
        Platform.MenuItem {
            text: qsTr("Show Duplicates")
            enabled: Library.countOf("duplicates") > 0
            onTriggered: { bar.photos.source = "duplicates"; bar.photos.query = ""; bar.photos.showing = -1; }
        }
        Platform.MenuSeparator {}
        // (Space, with no field in use: the window's keys have it.)
        Platform.MenuItem {
            text: bar.photos.viewing ? qsTr("Close Viewer") : qsTr("Open Viewer")
            enabled: bar.photos.viewing || (bar.photos.cursor >= 0 && !bar.photos.cards)
            onTriggered: bar.photos.toggleViewer()
        }
        // (A film open large: Space too.)
        Platform.MenuItem {
            text: bar.photos.filmPlaying ? qsTr("Stop Playback") : qsTr("Start Playback")
            shortcut: "Alt+Space"
            enabled: bar.photos.filmOpen
            onTriggered: bar.photos.act("play", bar.photos.togglePlay)
        }
        Platform.MenuSeparator {}
        // (A period, likewise.)
        Platform.MenuItem {
            text: bar.photos.targetFavorite
                ? (bar.some <= 1 ? qsTr("Unfavorite Photo") : qsTr("Unfavorite %1 Photos").arg(bar.some))
                : (bar.some <= 1 ? qsTr("Favorite Photo") : qsTr("Favorite %1 Photos").arg(bar.some))
            enabled: bar.some > 0
            onTriggered: bar.photos.toggleFavorite()
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            id: addMenu
            title: qsTr("Add to")
            enabled: bar.some > 0
            Instantiator {
                model: Library.albums
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: bar.photos.addTo(modelData.id)
                }
                onObjectAdded: (index, object) => addMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => addMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: Library.albums.length > 0 }
            Platform.MenuItem { text: qsTr("Choose Album…"); onTriggered: bar.photos.openAddToAlbumPicker() }
            Platform.MenuItem { text: qsTr("New Album"); onTriggered: bar.photos.newAlbum() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.photos.source === "hidden"
                ? (bar.some <= 1 ? qsTr("Unhide Photo") : qsTr("Unhide %1 Photos").arg(bar.some))
                : (bar.some <= 1 ? qsTr("Hide Photo") : qsTr("Hide %1 Photos").arg(bar.some))
            shortcut: "Ctrl+L"
            enabled: bar.some > 0
            onTriggered: bar.photos.act("hide", () => bar.photos.setHidden(bar.photos.source !== "hidden"))
        }
        // (Delete, with no field in use: the window's keys have it. In an
        // album it takes a picture out of the album; with Command, or
        // from here, it goes to the Trash.)
        Platform.MenuItem {
            text: bar.some <= 1 ? qsTr("Delete Photo") : qsTr("Delete %1 Photos").arg(bar.some)
            enabled: bar.some > 0
            onTriggered: bar.photos.deletePicked(true)
        }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem {
            text: qsTr("Aspect Ratio Grid")
            shortcut: "Alt+T"
            checkable: true
            checked: Prefs.whole
            onTriggered: bar.photos.act("whole", () => Prefs.whole = !Prefs.whole)
        }
        Platform.MenuItem {
            text: Prefs.showThumbnails ? qsTr("Hide Thumbnails") : qsTr("Show Thumbnails")
            shortcut: "Ctrl+Alt+T"
            enabled: bar.photos.viewing
            onTriggered: bar.photos.act("thumbnails", () => Prefs.showThumbnails = !Prefs.showThumbnails)
        }
        Platform.MenuItem {
            text: qsTr("Loop Video")
            checkable: true
            checked: Prefs.loopVideo
            enabled: bar.photos.viewing
            onTriggered: bar.photos.act("loopVideo", () => Prefs.loopVideo = !Prefs.loopVideo)
        }
        Platform.MenuItem {
            text: bar.photos.pipActive ? qsTr("Exit Picture in Picture") : qsTr("Enter Picture in Picture")
            shortcut: "Ctrl+Shift+P"
            enabled: bar.photos.filmOpen || bar.photos.pipActive
            onTriggered: bar.photos.act("pip", bar.photos.togglePip)
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Go to")
            Platform.MenuItem { text: qsTr("Library"); shortcut: "Ctrl+1"; checkable: true; checked: bar.photos.source === "library"; onTriggered: bar.photos.act("go-library", () => bar.photos.go("library")) }
            Platform.MenuItem { text: qsTr("Favorites"); shortcut: "Ctrl+2"; checkable: true; checked: bar.photos.source === "favorites"; onTriggered: bar.photos.act("go-favorites", () => bar.photos.go("favorites")) }
            Platform.MenuItem { text: qsTr("Recently Saved"); shortcut: "Ctrl+3"; checkable: true; checked: bar.photos.source === "recents"; onTriggered: bar.photos.act("go-recents", () => bar.photos.go("recents")) }
            Platform.MenuItem { text: qsTr("Videos"); shortcut: "Ctrl+4"; checkable: true; checked: bar.photos.source === "videos"; onTriggered: bar.photos.act("go-videos", () => bar.photos.go("videos")) }
            Platform.MenuItem { text: qsTr("Screenshots"); shortcut: "Ctrl+5"; checkable: true; checked: bar.photos.source === "screenshots"; onTriggered: bar.photos.act("go-screenshots", () => bar.photos.go("screenshots")) }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Zoom In"); shortcut: "Ctrl++"; enabled: !bar.photos.cards; onTriggered: bar.photos.act("in", bar.photos.zoomIn) }
        Platform.MenuItem { text: qsTr("Zoom Out"); shortcut: "Ctrl+-"; enabled: !bar.photos.cards; onTriggered: bar.photos.act("out", bar.photos.zoomOut) }
        Platform.MenuItem { text: bar.photos.viewing ? qsTr("Actual Size") : qsTr("Reset Zoom"); shortcut: "Ctrl+0"; enabled: !bar.photos.cards; onTriggered: bar.photos.act("zoomReset", bar.photos.zoomReset) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.photos.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar")
            shortcut: "Meta+Ctrl+S"
            onTriggered: bar.photos.act("sidebar", bar.photos.toggleSidebar)
        }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem {
            text: bar.photos.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen")
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.photos.visibility === Window.FullScreen ? bar.photos.showNormal() : bar.photos.showFullScreen()
        }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.photos.act("minimize", bar.photos.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.photos.toggleZoom() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Info"); shortcut: "Ctrl+I"; enabled: bar.some > 0; onTriggered: bar.photos.act("info", bar.photos.showInfo) }
        Platform.MenuItem { text: qsTr("Keyword Manager"); shortcut: "Ctrl+K"; onTriggered: bar.photos.act("keywords", bar.photos.openKeywordsManager) }
    }
}
