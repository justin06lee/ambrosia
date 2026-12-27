import QtQuick
import Photos

// The window's keys. Ctrl is Command here (the session's keyboard); each
// is also a menu item's shortcut, so the window runs it once (act). While
// a field has the keys, the keys a field knows (Copy, Select All) are its
// own. The keys with no Command (the arrows, Space, Delete, a period) are
// the window's own (PhotosWindow.qml).
Item {
    id: keys

    required property var window
    readonly property bool inField: {
        const f = window ? window.activeFocusItem : null;
        return !!(f && typeof f.copy === "function" && typeof f.selectAll === "function");
    }

    component Key: Shortcut {
        property string name
        property var run
        onActivated: keys.window.act(name, run)
        onActivatedAmbiguously: keys.window.act(name, run)
    }
    Key { sequences: ["Ctrl+N", "Meta+N"]; name: "new"; run: () => keys.window.newAlbum() }
    Key { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; name: "newSmartAlbum"; run: () => keys.window.newSmartAlbum() }
    Key { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; name: "newAlbumFolder"; run: () => keys.window.newAlbumFolder() }
    Key { sequences: ["Ctrl+Shift+I", "Meta+Shift+I"]; name: "import"; run: () => keys.window.importFiles() }
    Key { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; name: "export"; run: () => keys.window.exportPicked() }
    Key { sequences: ["Ctrl+P", "Meta+P"]; name: "print"; run: () => keys.window.printPicked() }
    Key { sequences: ["Ctrl+I", "Meta+I"]; name: "info"; run: () => keys.window.showInfo() }
    Key { sequences: ["Ctrl+K", "Meta+K"]; name: "keywords"; run: () => keys.window.openKeywordsManager() }
    Key { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: !keys.inField && keys.window.canUndoPhotoAction; name: "undo"; run: () => keys.window.undoPhotoAction() }
    Key { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: !keys.inField && keys.window.canRedoPhotoAction; name: "redo"; run: () => keys.window.redoPhotoAction() }
    Key { sequences: ["Ctrl+C", "Meta+C"]; enabled: !keys.inField; name: "copy"; run: () => keys.window.copyPicked() }
    Key { sequences: ["Ctrl+A", "Meta+A"]; enabled: !keys.inField; name: "all"; run: () => keys.window.pickAll() }
    Key { sequences: ["Ctrl+Alt+A", "Meta+Alt+A"]; name: "none"; run: () => keys.window.clearPicked() }
    Key { sequences: ["Ctrl+R", "Meta+R"]; name: "left"; run: () => keys.window.rotate(true) }
    Key { sequences: ["Ctrl+Alt+R", "Meta+Alt+R"]; name: "right"; run: () => keys.window.rotate(false) }
    Key { sequences: ["Ctrl+E", "Meta+E"]; name: "autoEnhance"; run: () => keys.window.autoEnhancePicked() }
    Key { sequences: ["Ctrl+Return", "Meta+Return"]; name: "editPhoto"; run: () => keys.window.toggleEditMode() }
    Key { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; name: "copyAdj"; run: () => keys.window.copyAdjustments() }
    Key { sequences: ["Ctrl+Shift+V", "Meta+Shift+V"]; name: "pasteAdj"; run: () => keys.window.pasteAdjustments() }
    Key { sequences: ["Ctrl+D", "Meta+D"]; name: "duplicate"; run: () => keys.window.duplicatePicked() }
    Key { sequences: ["Ctrl+L", "Meta+L"]; name: "hide"; run: () => keys.window.setHidden(keys.window.source !== "hidden") }
    Key { sequences: ["Alt+T"]; name: "whole"; run: () => Prefs.whole = !Prefs.whole }
    Key { sequences: ["Ctrl+Alt+T", "Meta+Alt+T"]; enabled: keys.window.viewing; name: "thumbnails"; run: () => Prefs.showThumbnails = !Prefs.showThumbnails }
    Key { sequences: ["Alt+Space"]; name: "play"; run: () => keys.window.togglePlay() }
    Key { sequences: ["Ctrl+Shift+P", "Meta+Shift+P"]; name: "pip"; run: () => keys.window.togglePip() }
    Key { sequences: ["Ctrl+1", "Meta+1"]; name: "go-library"; run: () => keys.window.go("library") }
    Key { sequences: ["Ctrl+2", "Meta+2"]; name: "go-favorites"; run: () => keys.window.go("favorites") }
    Key { sequences: ["Ctrl+3", "Meta+3"]; name: "go-recents"; run: () => keys.window.go("recents") }
    Key { sequences: ["Ctrl+4", "Meta+4"]; name: "go-videos"; run: () => keys.window.go("videos") }
    Key { sequences: ["Ctrl+5", "Meta+5"]; name: "go-screenshots"; run: () => keys.window.go("screenshots") }
    Key { sequences: ["Ctrl++", "Ctrl+=", "Meta++", "Meta+="]; name: "in"; run: () => keys.window.zoomIn() }
    Key { sequences: ["Ctrl+-", "Meta+-"]; name: "out"; run: () => keys.window.zoomOut() }
    Key { sequences: ["Ctrl+0", "Meta+0"]; name: "zoomReset"; run: () => keys.window.zoomReset() }
    Key { sequences: ["Meta+Ctrl+S", "Ctrl+Alt+S", "Meta+Alt+S"]; name: "sidebar"; run: () => keys.window.toggleSidebar() }
    Key { sequences: ["Ctrl+W", "Meta+W"]; name: "close"; run: () => keys.window.closeFront() }
    Key { sequences: ["Ctrl+M", "Meta+M"]; name: "minimize"; run: () => keys.window.showMinimized() }
    Key { sequences: ["Ctrl+Q", "Meta+Q"]; name: "quit"; run: () => keys.window.close() }
    Key { sequences: ["Ctrl+,", "Meta+,"]; name: "settings"; run: () => keys.window.showSettings() }
    Key { sequences: ["Ctrl+F", "Meta+F"]; name: "search"; run: () => keys.window.search() }
}
