import QtQuick
import Ambrosia

// LoginWindow Unexpected Shutdown Recovery sheet (RestartTALWarning, 413x176).
// Pixel-matched against macOS 26 loginwindow.app (RestartTALWarning.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 413
    implicitHeight: 176
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string countdownText: "If you do nothing, the computer will continue the login in\n1 minute."

    signal cancelled()
    signal openClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 90
        y: 20
        width: 305
        wrapMode: Text.WordWrap
        text: "You shut down your computer because of\na problem."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 90
        y: 60
        width: 305
        wrapMode: Text.WordWrap
        text: "If you want to open the applications that were open when\nyou shut down, click Open."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    Text {
        x: 90
        y: 96
        width: 305
        wrapMode: Text.WordWrap
        text: root.countdownText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    Rectangle {
        x: 249
        y: 132
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 327
        y: 132
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Open"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.openClicked() }
    }
}
