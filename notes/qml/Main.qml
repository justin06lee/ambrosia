import QtQuick
import Notes

// Notes itself: its main window, which makes the windows notes have of
// their own. It goes when its last window does (a Mac's stays in the Dock
// without one); a note is written as it is typed, so nothing is lost by
// it.
QtObject {
    id: main

    property var quitHandler: () => Qt.quit()

    property NotesWindow window: NotesWindow {
        onClosing: (close) => {
            if (close.accepted && windows.length === 0)
                Qt.callLater(main.quitHandler);
        }
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
        function onNewNoteRequested() {
            main.window.newNote();
        }
        function onQuickNoteRequested() {
            main.window.quickNote();
        }
    }

    Component.onCompleted: {
        main.window.visible = true;
        const files = App.takeFiles();
        if (files.length > 0)
            main.window.importExternalFiles(files);
        if (App.takeQuickNote())
            main.window.quickNote();
        else if (App.takeNewNote())
            main.window.newNote();
    }
}
