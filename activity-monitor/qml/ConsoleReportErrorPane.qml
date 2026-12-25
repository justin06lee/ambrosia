import QtQuick
import Ambrosia

// Console Report Unreadable / Empty state pane, pixel-matched to macOS 27.3
// Console.app ReportViewController.nib (361×199 pt).
Rectangle {
    id: root

    implicitWidth: 361
    implicitHeight: 199
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Unable to read the file"

    Text {
        anchors.centerIn: parent
        text: root.message
        color: root.dark ? "#d8d8d8" : "#555555"
        font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
}
