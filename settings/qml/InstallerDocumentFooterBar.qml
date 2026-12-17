import QtQuick
import Ambrosia

// Installer.app ReadMe / License document footer bar (Print... / Save..., 230x35).
// Pixel-matched against macOS 26 Installer.app (License.nib / ReadMe.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 230
    implicitHeight: 35
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string printText: "Print..."
    property string saveText: "Save..."

    signal printClicked()
    signal saveClicked()

    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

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
