import QtQuick
import Reminders

// Reminders itself: its one window. It goes when the window does (a Mac's
// stays in the Dock without one); a reminder is written as it is changed,
// so nothing is lost by it.
QtObject {
    id: main

    property RemindersWindow window: RemindersWindow {
        onClosing: Qt.callLater(Qt.quit)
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
