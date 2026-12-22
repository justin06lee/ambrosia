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
        Platform.MenuItem { text: "Delete Playlist"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: { Library.deletePlaylist(bar.win.selectedPlaylist); bar.win.go("playlists", ""); } }
        Platform.MenuItem { text: "Burn Playlist to Disc…"; enabled: bar.win.section === "playlist" && bar.win.selectedPlaylist !== ""; onTriggered: bar.win.openBurnSettings() }
        Platform.MenuItem { text: "Import…"; shortcut: "Ctrl+O"; onTriggered: App.chooseFiles() }
        Platform.MenuItem { text: "Convert ID3 Tags…"; onTriggered: bar.win.openConvertID3() }
        Platform.MenuItem { text: "Organize Library…"; onTriggered: bar.win.openOrganizeLibrary() }
        Platform.MenuItem { text: "Home Sharing Settings…"; onTriggered: bar.win.openHomeSharing() }
        Platform.MenuItem { text: "Rescan Library"; shortcut: "Ctrl+R"; onTriggered: Library.rescan() }
        Platform.MenuItem { text: "Show in Files"; shortcut: "Ctrl+Shift+R"; enabled: !!(Library.currentTrack && Library.currentTrack.path); onTriggered: bar.win.revealCurrentTrack() }
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; onTriggered: bar.win.openPrint() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close Window"; shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Menu {
        title: "Controls"
        Platform.MenuItem { text: Library.playing ? "Pause" : "Play"; shortcut: "Space"; onTriggered: Library.togglePlay() }
        Platform.MenuItem { text: "Next"; shortcut: "Ctrl+Right"; onTriggered: Library.next() }
        Platform.MenuItem { text: "Previous"; shortcut: "Ctrl+Left"; onTriggered: Library.previous() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Increase Volume"; shortcut: "Ctrl+Up"; onTriggered: Library.volume = Math.min(1, Library.volume + 0.1) }
        Platform.MenuItem { text: "Decrease Volume"; shortcut: "Ctrl+Down"; onTriggered: Library.volume = Math.max(0, Library.volume - 0.1) }
        Platform.MenuItem { text: Library.muted ? "Unmute" : "Mute"; shortcut: "Ctrl+Alt+Down"; onTriggered: Library.muted = !Library.muted }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (Library.favorites, Library.isFavorite(Library.currentTrack.path || "")) ? "Undo Favorite" : "Favorite"
            shortcut: "Ctrl+Shift+L"
            enabled: !!(Library.currentTrack && Library.currentTrack.path)
            onTriggered: Library.toggleFavorite(Library.currentTrack.path)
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
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: "Home"; shortcut: "Ctrl+1"; onTriggered: bar.win.go("home", "") }
        Platform.MenuItem { text: "Recently Added"; shortcut: "Ctrl+2"; onTriggered: bar.win.go("recent", "") }
        Platform.MenuItem { text: "Albums"; shortcut: "Ctrl+3"; onTriggered: bar.win.go("albums", "") }
        Platform.MenuItem { text: "Songs"; shortcut: "Ctrl+4"; onTriggered: bar.win.go("songs", "") }
        Platform.MenuItem { text: "Search"; shortcut: "Ctrl+F"; onTriggered: bar.win.go("search", "") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.sidebarShown ? "Hide Sidebar" : "Show Sidebar"; shortcut: "Ctrl+Alt+S"; enabled: !bar.win.miniPlayer; onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown }
        Platform.MenuItem { text: bar.win.queueOpen ? "Hide Playing Next" : "Show Playing Next"; shortcut: "Ctrl+Alt+U"; onTriggered: { bar.win.queueOpen = !bar.win.queueOpen; if (bar.win.queueOpen) bar.win.lyricsOpen = false; } }
        Platform.MenuItem { text: bar.win.lyricsOpen ? "Hide Lyrics" : "Show Lyrics"; shortcut: "Ctrl+Alt+L"; onTriggered: { bar.win.lyricsOpen = !bar.win.lyricsOpen; if (bar.win.lyricsOpen) bar.win.queueOpen = false; } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.win.showMinimized() }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.miniPlayer ? "Switch to Full Player" : "Switch to MiniPlayer"; shortcut: "Ctrl+Shift+M"; onTriggered: bar.win.toggleMiniPlayer() }
        Platform.MenuItem { text: "Equalizer Presets…"; shortcut: "Ctrl+Alt+E"; onTriggered: bar.win.openEQPresets() }
    }
}
