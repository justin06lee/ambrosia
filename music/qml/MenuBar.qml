import QtQuick
import Qt.labs.platform as Platform
import Music

Platform.MenuBar {
    id: bar
    required property var win

    component Menu: Platform.Menu {
        onAboutToShow: bar.win.menusOpen += 1
        onAboutToHide: bar.win.menusOpen = Math.max(0, bar.win.menusOpen - 1)
    }

    Platform.Menu {
        onAboutToShow: bar.win.shellOpen = true
        onAboutToHide: bar.win.shellOpen = false
        title: qsTr("Music")
        Platform.MenuItem { text: qsTr("About Music"); onTriggered: About.show("Music", "org.ambrosia.music") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: Preferences.show("Music", "SettingsWindow") }
        Platform.MenuItem { text: qsTr("Sign In to Store…"); onTriggered: bar.win.openStoreAuth() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Quit Music"); shortcut: "Ctrl+Q"; onTriggered: Qt.quit() }
    }
    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Playlist"); shortcut: "Ctrl+N"; onTriggered: bar.win.createNewPlaylist() }
        Platform.MenuItem { text: qsTr("New Smart Playlist…"); shortcut: "Ctrl+Alt+N"; onTriggered: bar.win.openSmartPlaylist() }
        Platform.MenuItem { text: qsTr("Edit Playlist Description…"); enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.openPlaylistDescription() }
        Platform.MenuItem { text: qsTr("Delete Playlist"); enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.deletePlaylistWithUndo(bar.win.selectedPlaylist) }
        Platform.MenuItem { text: qsTr("Burn Playlist to Disc…"); enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.openBurnSettings() }
        Platform.MenuItem { text: qsTr("Import…"); shortcut: "Ctrl+O"; onTriggered: App.chooseFiles() }
        Menu {
            title: qsTr("Library")
            Platform.MenuItem { text: qsTr("Import Playlist…"); shortcut: "Ctrl+Shift+O"; onTriggered: App.chooseImportPlaylist() }
            Platform.MenuItem { text: qsTr("Export Playlist…"); enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.exportSelectedPlaylist() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Organize Library…"); onTriggered: bar.win.openOrganizeLibrary() }
            Platform.MenuItem { text: qsTr("Rescan Library"); shortcut: "Ctrl+R"; onTriggered: Library.rescan() }
        }
        Platform.MenuItem { text: qsTr("Convert ID3 Tags…"); onTriggered: bar.win.openConvertID3() }
        Platform.MenuItem { text: qsTr("Home Sharing Settings…"); onTriggered: bar.win.openHomeSharing() }
        Platform.MenuItem { text: qsTr("Show in Files"); shortcut: "Ctrl+Shift+R"; enabled: !!(Library.currentTrack && Library.currentTrack.path); onTriggered: bar.win.revealCurrentTrack() }
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.win.printableTracks().length > 0; onTriggered: bar.win.openPrint() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close Window"); shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.undoMusicActionLabel !== "" ? qsTr("Undo %1").arg(bar.win.undoMusicActionLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.win.canUndoMusicAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.win.undoMusicAction();
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.redoMusicActionLabel !== "" ? qsTr("Redo %1").arg(bar.win.redoMusicActionLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.win.canRedoMusicAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.win.redoMusicAction();
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); } }
        Platform.MenuItem { text: qsTr("Copy"); shortcut: "Ctrl+C"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); } }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); } }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find…"); shortcut: "Ctrl+F"; onTriggered: bar.win.go("search", "") }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Back"); shortcut: "Ctrl+["; enabled: bar.win.selectedAlbum !== "" || bar.win.selectedArtist !== "" || bar.win.navBackStack.length > 0; onTriggered: bar.win.goBack() }
        Platform.MenuItem { text: qsTr("Forward"); shortcut: "Ctrl+]"; enabled: bar.win.navForwardStack.length > 0; onTriggered: bar.win.goForward() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Home"); shortcut: "Ctrl+1"; onTriggered: bar.win.go("home", "") }
        Platform.MenuItem { text: qsTr("Recently Added"); shortcut: "Ctrl+2"; onTriggered: bar.win.go("recent", "") }
        Platform.MenuItem { text: qsTr("Albums"); shortcut: "Ctrl+3"; onTriggered: bar.win.go("albums", "") }
        Platform.MenuItem { text: qsTr("Songs"); shortcut: "Ctrl+4"; onTriggered: bar.win.go("songs", "") }
        Platform.MenuItem { text: qsTr("Search"); shortcut: "Ctrl+5"; onTriggered: bar.win.go("search", "") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); shortcut: "Ctrl+Alt+S"; enabled: !bar.win.miniPlayer; onTriggered: bar.win.act("sidebar", () => { bar.win.sidebarShown = !bar.win.sidebarShown; }) }
        Platform.MenuItem { text: bar.win.queueOpen ? qsTr("Hide Playing Next") : qsTr("Show Playing Next"); shortcut: "Ctrl+Alt+U"; onTriggered: bar.win.act("queue", () => bar.win.toggleQueue()) }
        Platform.MenuItem { text: bar.win.lyricsOpen ? qsTr("Hide Lyrics") : qsTr("Show Lyrics"); shortcut: "Ctrl+Alt+L"; onTriggered: bar.win.act("lyrics", () => bar.win.toggleLyrics()) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen() }
    }
    Menu {
        id: controlsMenu
        title: qsTr("Controls")
        readonly property bool hasTracks: (Library.tracks && Library.tracks.length > 0) || Boolean(Library.currentTrack && Library.currentTrack.path)
        readonly property bool hasQueue: (Library.queue && Library.queue.length > 0) || (Library.tracks && Library.tracks.length > 0)
        Platform.MenuItem { text: Library.playing ? qsTr("Pause") : qsTr("Play"); shortcut: editMenu.field === null ? "Space" : ""; enabled: controlsMenu.hasTracks; onTriggered: Library.togglePlay() }
        Platform.MenuItem { text: qsTr("Next"); shortcut: "Ctrl+Right"; enabled: controlsMenu.hasQueue; onTriggered: Library.next() }
        Platform.MenuItem { text: qsTr("Previous"); shortcut: "Ctrl+Left"; enabled: controlsMenu.hasQueue; onTriggered: Library.previous() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Increase Volume"); shortcut: "Ctrl+Up"; onTriggered: Library.volume = Math.min(1, Library.volume + 0.1) }
        Platform.MenuItem { text: qsTr("Decrease Volume"); shortcut: "Ctrl+Down"; onTriggered: Library.volume = Math.max(0, Library.volume - 0.1) }
        Platform.MenuItem { text: Library.muted ? qsTr("Unmute") : qsTr("Mute"); shortcut: "Ctrl+Alt+Down"; onTriggered: bar.win.act("mute", () => { Library.muted = !Library.muted; }) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (Library.favorites, Library.isFavorite(Library.currentTrack.path || "")) ? qsTr("Undo Favorite") : qsTr("Favorite")
            shortcut: "Ctrl+Shift+L"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.act("favorite", () => bar.win.toggleFavoriteWithUndo(Library.currentTrack.path))
        }
        Platform.MenuItem {
            text: qsTr("Go to Current Song")
            shortcut: "Ctrl+L"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.act("goCurrent", () => bar.win.goToCurrentSong())
        }
        Platform.MenuItem {
            text: qsTr("Get Info")
            shortcut: "Ctrl+I"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.act("info", () => bar.win.openSongInfo(null))
        }
        Platform.MenuItem { text: qsTr("Clear Playing Next"); enabled: Library.queue.length > 0; onTriggered: Library.clearQueue() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Shuffle"); checkable: true; checked: Library.shuffle; onTriggered: Library.shuffle = !Library.shuffle }
        Platform.MenuItem { text: qsTr("Repeat: ") + Library.repeatMode; onTriggered: Library.cycleRepeat() }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Sleep Timer")
            Platform.MenuItem { text: qsTr("Off"); checkable: true; checked: bar.win.sleepTimerMode === ""; onTriggered: bar.win.setSleepTimer("") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("15 Minutes"); checkable: true; checked: bar.win.sleepTimerMode === "15m"; onTriggered: bar.win.setSleepTimer("15m") }
            Platform.MenuItem { text: qsTr("30 Minutes"); checkable: true; checked: bar.win.sleepTimerMode === "30m"; onTriggered: bar.win.setSleepTimer("30m") }
            Platform.MenuItem { text: qsTr("45 Minutes"); checkable: true; checked: bar.win.sleepTimerMode === "45m"; onTriggered: bar.win.setSleepTimer("45m") }
            Platform.MenuItem { text: qsTr("1 Hour"); checkable: true; checked: bar.win.sleepTimerMode === "60m"; onTriggered: bar.win.setSleepTimer("60m") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("When Current Song Ends"); checkable: true; checked: bar.win.sleepTimerMode === "track"; onTriggered: bar.win.setSleepTimer("track") }
        }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.win.showMinimized() }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.miniPlayer ? qsTr("Switch to Full Player") : qsTr("Switch to MiniPlayer"); shortcut: "Ctrl+Shift+M"; onTriggered: bar.win.act("miniPlayer", () => bar.win.toggleMiniPlayer()) }
        Platform.MenuItem { text: qsTr("Keep MiniPlayer on Top"); checkable: true; checked: Prefs.keepMiniPlayerOnTop; onTriggered: Prefs.keepMiniPlayerOnTop = !Prefs.keepMiniPlayerOnTop }
        Platform.MenuItem { text: bar.win.fullScreenPlayerOpen ? qsTr("Exit Full-Screen Player") : qsTr("Full-Screen Player"); shortcut: "Ctrl+Shift+F"; onTriggered: bar.win.act("fullScreen", () => bar.win.toggleFullScreenPlayer()) }
        Platform.MenuItem { text: qsTr("Equalizer Presets…"); shortcut: "Ctrl+Alt+E"; onTriggered: bar.win.act("eq", () => bar.win.openEQPresets()) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visualizerOpen ? qsTr("Hide Visualizer") : qsTr("Visualizer"); shortcut: "Ctrl+T"; onTriggered: bar.win.act("visualizer", () => bar.win.toggleVisualizer()) }
        Menu {
            title: qsTr("Visualizer Settings")
            Platform.MenuItem { text: qsTr("Nebula"); checkable: true; checked: bar.win.visualizerStyle === "nebula"; onTriggered: { bar.win.visualizerStyle = "nebula"; bar.win.visualizerOpen = true; } }
            Platform.MenuItem { text: qsTr("Spectrum"); checkable: true; checked: bar.win.visualizerStyle === "spectrum"; onTriggered: { bar.win.visualizerStyle = "spectrum"; bar.win.visualizerOpen = true; } }
            Platform.MenuItem { text: qsTr("Waveform"); checkable: true; checked: bar.win.visualizerStyle === "waveform"; onTriggered: { bar.win.visualizerStyle = "waveform"; bar.win.visualizerOpen = true; } }
        }
    }
}
