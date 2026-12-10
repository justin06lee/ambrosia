import QtQuick
import Calendar

// Calendar itself: its one window. It goes when the window does (a Mac's
// stays in the Dock without one); an event is written as it is changed,
// so nothing is lost by it.
QtObject {
    id: main

    property CalendarWindow window: CalendarWindow {
        onClosing: Qt.callLater(Qt.quit)
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
        function onFilesGiven(files) {
            main.window.takeIn(files);
        }
    }

    Component.onCompleted: main.window.visible = true
}
