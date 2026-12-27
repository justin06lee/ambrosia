import QtQuick
import Photos

// Photos itself: its one window. It goes when the window does (a Mac's
// stays in the Dock without one); nothing is lost by it: what is said of
// a picture is written as it is said.
QtObject {
    id: main

    property PhotosWindow window: PhotosWindow {
        onClosing: (close) => {
            if (close.accepted)
                Qt.callLater(Qt.quit);
        }
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            main.window.visible = true;
            App.activate(main.window);
        }
        function onFilesGiven(files) {
            main.window.bringIn(files);
        }
    }

    Component.onCompleted: main.window.visible = true
}
