import QtQuick
import Ambrosia

// Installer.app Package Selection Customize footer bar (230x35).
// Pixel-matched against macOS 27.3 Golden Gate Installer.app (PackageSelection.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 230
    implicitHeight: 35
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string customizeText: "Customize"

    signal customizeClicked()

    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    // Customize button (5, 6, 88.5x24)
    Rectangle {
        x: 5
        y: 6
        width: 88.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.customizeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.customizeClicked()
        }
    }
}
