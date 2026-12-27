import QtQuick
import Calendar

// Calendar itself: its one window. It goes when the window does (a Mac's
// stays in the Dock without one); an event is written as it is changed,
// so nothing is lost by it.
QtObject {
    id: main

    property CalendarWindow window: CalendarWindow {
        onClosing: (close) => { if (close.accepted) Qt.callLater(Qt.quit); }
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
        // (Asked by the watch's banner: the day its event is on.)
        function onDayAsked(day) {
            if (/^\d{4}-\d{2}-\d{2}$/.test(day))
                main.window.goTo(day);
        }
        function onFilesGiven(files) {
            main.window.takeIn(files);
        }
        function onNewEventRequested() {
            main.window.newEvent();
        }
    }

    Component.onCompleted: {
        main.window.visible = true;
        if (App.takeNewEvent())
            Qt.callLater(() => main.window.newEvent());
    }
}
