import QtQuick
import Ambrosia

// Installer.app ReadMe / License document footer bar (Print… / Save…, 230x35).
// Pixel-matched against macOS 27.3 Golden Gate Installer.app (License.nib / ReadMe.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 230
    implicitHeight: 35
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string printText: "Print\u2026"
    property string saveText: "Save\u2026"

    signal printClicked()
    signal saveClicked()

    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    // Print... button (5, 6, 88x24)
    Rectangle {
        x: 5
        y: 6
        width: 88
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.printText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.printClicked()
        }
    }

    // Save... button (105, 6, 88x24)
    Rectangle {
        x: 105
        y: 6
        width: 88
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.saveText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
