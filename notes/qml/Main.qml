import QtQuick
import Notes

// Notes itself: its main window, which makes the windows notes have of
// their own. It goes when its last window does (a Mac's stays in the Dock
// without one); a note is written as it is typed, so nothing is lost by
// it.
QtObject {
    id: main

    property NotesWindow window: NotesWindow {
        onClosing: {
            if (windows.length === 0)
                Qt.callLater(Qt.quit);
        }
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
    }

    Component.onCompleted: main.window.visible = true
}
