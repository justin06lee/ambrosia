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
        title: "Music"
        Platform.MenuItem { text: "About Music"; onTriggered: About.show("Music", "org.ambrosia.music") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: Preferences.show("Music", "SettingsWindow") }
        Platform.MenuItem { text: "Sign In to Store…"; onTriggered: bar.win.openStoreAuth() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Quit Music"; shortcut: "Ctrl+Q"; onTriggered: Qt.quit() }
    }
    Menu {
        title: "File"
        Platform.MenuItem { text: "New Playlist"; shortcut: "Ctrl+N"; onTriggered: bar.win.createNewPlaylist() }
        Platform.MenuItem { text: "New Smart Playlist…"; shortcut: "Ctrl+Alt+N"; onTriggered: bar.win.openSmartPlaylist() }
        Platform.MenuItem { text: "Edit Playlist Description…"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.openPlaylistDescription() }
        Platform.MenuItem { text: "Delete Playlist"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.deletePlaylistWithUndo(bar.win.selectedPlaylist) }
        Platform.MenuItem { text: "Burn Playlist to Disc…"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.openBurnSettings() }
        Platform.MenuItem { text: "Import…"; shortcut: "Ctrl+O"; onTriggered: App.chooseFiles() }
        Menu {
            title: "Library"
            Platform.MenuItem { text: "Import Playlist…"; shortcut: "Ctrl+Shift+O"; onTriggered: App.chooseImportPlaylist() }
            Platform.MenuItem { text: "Export Playlist…"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.exportSelectedPlaylist() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Organize Library…"; onTriggered: bar.win.openOrganizeLibrary() }
            Platform.MenuItem { text: "Rescan Library"; shortcut: "Ctrl+R"; onTriggered: Library.rescan() }
        }
        Platform.MenuItem { text: "Convert ID3 Tags…"; onTriggered: bar.win.openConvertID3() }
        Platform.MenuItem { text: "Home Sharing Settings…"; onTriggered: bar.win.openHomeSharing() }
        Platform.MenuItem { text: "Show in Files"; shortcut: "Ctrl+Shift+R"; enabled: !!(Library.currentTrack && Library.currentTrack.path); onTriggered: bar.win.revealCurrentTrack() }
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; enabled: bar.win.printableTracks().length > 0; onTriggered: bar.win.openPrint() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close Window"; shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.undoMusicActionLabel !== "" ? ("Undo " + bar.win.undoMusicActionLabel) : "Undo"
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.win.canUndoMusicAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.win.undoMusicAction();
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.redoMusicActionLabel !== "" ? ("Redo " + bar.win.redoMusicActionLabel) : "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.win.canRedoMusicAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.win.redoMusicAction();
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Cut"; shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); } }
        Platform.MenuItem { text: "Copy"; shortcut: "Ctrl+C"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); } }
        Platform.MenuItem { text: "Paste"; shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); } }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Find…"; shortcut: "Ctrl+F"; onTriggered: bar.win.go("search", "") }
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: "Back"; shortcut: "Ctrl+["; enabled: bar.win.selectedAlbum !== "" || bar.win.selectedArtist !== "" || bar.win.navBackStack.length > 0; onTriggered: bar.win.goBack() }
        Platform.MenuItem { text: "Forward"; shortcut: "Ctrl+]"; enabled: bar.win.navForwardStack.length > 0; onTriggered: bar.win.goForward() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Home"; shortcut: "Ctrl+1"; onTriggered: bar.win.go("home", "") }
        Platform.MenuItem { text: "Recently Added"; shortcut: "Ctrl+2"; onTriggered: bar.win.go("recent", "") }
        Platform.MenuItem { text: "Albums"; shortcut: "Ctrl+3"; onTriggered: bar.win.go("albums", "") }
        Platform.MenuItem { text: "Songs"; shortcut: "Ctrl+4"; onTriggered: bar.win.go("songs", "") }
        Platform.MenuItem { text: "Search"; shortcut: "Ctrl+5"; onTriggered: bar.win.go("search", "") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.sidebarShown ? "Hide Sidebar" : "Show Sidebar"; shortcut: "Ctrl+Alt+S"; enabled: !bar.win.miniPlayer; onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown }
        Platform.MenuItem { text: bar.win.queueOpen ? "Hide Playing Next" : "Show Playing Next"; shortcut: "Ctrl+Alt+U"; onTriggered: { bar.win.queueOpen = !bar.win.queueOpen; if (bar.win.queueOpen) bar.win.lyricsOpen = false; } }
        Platform.MenuItem { text: bar.win.lyricsOpen ? "Hide Lyrics" : "Show Lyrics"; shortcut: "Ctrl+Alt+L"; onTriggered: { bar.win.lyricsOpen = !bar.win.lyricsOpen; if (bar.win.lyricsOpen) bar.win.queueOpen = false; } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen() }
    }
    Menu {
        id: controlsMenu
        title: "Controls"
        readonly property bool hasTracks: (Library.tracks && Library.tracks.length > 0) || Boolean(Library.currentTrack && Library.currentTrack.path)
        readonly property bool hasQueue: (Library.queue && Library.queue.length > 0) || (Library.tracks && Library.tracks.length > 0)
        Platform.MenuItem { text: Library.playing ? "Pause" : "Play"; shortcut: editMenu.field === null ? "Space" : ""; enabled: controlsMenu.hasTracks; onTriggered: Library.togglePlay() }
        Platform.MenuItem { text: "Next"; shortcut: "Ctrl+Right"; enabled: controlsMenu.hasQueue; onTriggered: Library.next() }
        Platform.MenuItem { text: "Previous"; shortcut: "Ctrl+Left"; enabled: controlsMenu.hasQueue; onTriggered: Library.previous() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Increase Volume"; shortcut: "Ctrl+Up"; onTriggered: Library.volume = Math.min(1, Library.volume + 0.1) }
        Platform.MenuItem { text: "Decrease Volume"; shortcut: "Ctrl+Down"; onTriggered: Library.volume = Math.max(0, Library.volume - 0.1) }
        Platform.MenuItem { text: Library.muted ? "Unmute" : "Mute"; shortcut: "Ctrl+Alt+Down"; onTriggered: Library.muted = !Library.muted }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (Library.favorites, Library.isFavorite(Library.currentTrack.path || "")) ? "Undo Favorite" : "Favorite"
            shortcut: "Ctrl+Shift+L"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.toggleFavoriteWithUndo(Library.currentTrack.path)
        }
        Platform.MenuItem {
            text: "Go to Current Song"
            shortcut: "Ctrl+L"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.goToCurrentSong()
        }
        Platform.MenuItem {
            text: "Get Info"
            shortcut: "Ctrl+I"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: bar.win.openSongInfo(null)
        }
        Platform.MenuItem { text: "Clear Playing Next"; enabled: Library.queue.length > 0; onTriggered: Library.clearQueue() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Shuffle"; checkable: true; checked: Library.shuffle; onTriggered: Library.shuffle = !Library.shuffle }
        Platform.MenuItem { text: "Repeat: " + Library.repeatMode; onTriggered: Library.cycleRepeat() }
        Platform.MenuSeparator {}
        Menu {
            title: "Sleep Timer"
            Platform.MenuItem { text: "Off"; checkable: true; checked: bar.win.sleepTimerMode === ""; onTriggered: bar.win.setSleepTimer("") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "15 Minutes"; checkable: true; checked: bar.win.sleepTimerMode === "15m"; onTriggered: bar.win.setSleepTimer("15m") }
            Platform.MenuItem { text: "30 Minutes"; checkable: true; checked: bar.win.sleepTimerMode === "30m"; onTriggered: bar.win.setSleepTimer("30m") }
            Platform.MenuItem { text: "45 Minutes"; checkable: true; checked: bar.win.sleepTimerMode === "45m"; onTriggered: bar.win.setSleepTimer("45m") }
            Platform.MenuItem { text: "1 Hour"; checkable: true; checked: bar.win.sleepTimerMode === "60m"; onTriggered: bar.win.setSleepTimer("60m") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "When Current Song Ends"; checkable: true; checked: bar.win.sleepTimerMode === "track"; onTriggered: bar.win.setSleepTimer("track") }
        }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.win.showMinimized() }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.miniPlayer ? "Switch to Full Player" : "Switch to MiniPlayer"; shortcut: "Ctrl+Shift+M"; onTriggered: bar.win.toggleMiniPlayer() }
        Platform.MenuItem { text: "Keep MiniPlayer on Top"; checkable: true; checked: Prefs.keepMiniPlayerOnTop; onTriggered: Prefs.keepMiniPlayerOnTop = !Prefs.keepMiniPlayerOnTop }
        Platform.MenuItem { text: bar.win.fullScreenPlayerOpen ? "Exit Full-Screen Player" : "Full-Screen Player"; shortcut: "Ctrl+Shift+F"; onTriggered: bar.win.toggleFullScreenPlayer() }
        Platform.MenuItem { text: "Equalizer Presets…"; shortcut: "Ctrl+Alt+E"; onTriggered: bar.win.openEQPresets() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visualizerOpen ? "Hide Visualizer" : "Visualizer"; shortcut: "Ctrl+T"; onTriggered: bar.win.toggleVisualizer() }
        Menu {
            title: "Visualizer Settings"
            Platform.MenuItem { text: "Nebula"; checkable: true; checked: bar.win.visualizerStyle === "nebula"; onTriggered: { bar.win.visualizerStyle = "nebula"; bar.win.visualizerOpen = true; } }
            Platform.MenuItem { text: "Spectrum"; checkable: true; checked: bar.win.visualizerStyle === "spectrum"; onTriggered: { bar.win.visualizerStyle = "spectrum"; bar.win.visualizerOpen = true; } }
            Platform.MenuItem { text: "Waveform"; checkable: true; checked: bar.win.visualizerStyle === "waveform"; onTriggered: { bar.win.visualizerStyle = "waveform"; bar.win.visualizerOpen = true; } }
        }
    }
}
