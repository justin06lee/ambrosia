import QtQuick
import Reminders

// Reminders itself: its one window. It goes when the window does (a Mac's
// stays in the Dock without one); a reminder is written as it is changed,
// so nothing is lost by it.
QtObject {
    id: main

    property RemindersWindow window: RemindersWindow {
        onClosing: (close) => { if (close.accepted) Qt.callLater(Qt.quit); }
    }

    function openFiles(urls) {
        if (!urls || urls.length === 0) return;
        const parsed = [];
        for (let i = 0; i < urls.length; i++) {
            const f = App.readIcsFile(urls[i]);
            if (f && (f.text || f.error)) parsed.push(f);
        }
        if (parsed.length > 0)
            main.window.importIcsFiles(parsed);
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
        function onFilesGiven(urls) {
            main.openFiles(urls);
        }
        function onNewReminderRequested() {
            main.window.newReminder();
        }
    }

    Component.onCompleted: {
        main.window.visible = true;
        main.openFiles(App.takeFiles());
        if (App.takeNewReminder())
            Qt.callLater(() => main.window.newReminder());
    }
}
