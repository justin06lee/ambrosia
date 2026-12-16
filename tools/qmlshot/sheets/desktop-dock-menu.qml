import QtQuick
import Quickshell
import "../parts"
import "../../../out/build/qmlshot/shell"

// An app's menu in the Dock, opened with the right button.
Desk {
    then: () => {
        shotPointer.click(504, 862, Qt.RightButton);
        after.start();
    }
    Timer {
        id: after
        interval: 200
        onTriggered: shotPointer.move(504, 720)
    }
}
