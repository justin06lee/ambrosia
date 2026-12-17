import QtQuick
import Ambrosia

// Console Report Unreadable / Empty state pane, pixel-matched to macOS 26
// Console.app ReportViewController.nib (361×199 pt).
Rectangle {
    id: root

    implicitWidth: 361
    implicitHeight: 199
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Unable to read the file"

    Text {
        anchors.centerIn: parent
        text: root.message
        color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont; font.pixelSize: 13
    }
}
