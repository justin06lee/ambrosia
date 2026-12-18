import QtQuick
import Ambrosia

// macOS 26 Logout Retry Action Bar — pixel-matched to LogoutInterrupt-view-643x30 (643x30pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal cancelled()
    signal tryAgain()

    width: 643
    height: 30
    implicitWidth: 643
    implicitHeight: 30
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        x: 0
        y: 3
        width: 108
        height: 24
        radius: 6
        color: cancelArea.pressed
            ? (root.dark ? "#3c3c3c" : "#d6d6d6")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 116
        y: 3
        width: 108
        height: 24
        radius: 6
        color: retryArea.pressed
            ? (root.dark ? "#3c3c3c" : "#d6d6d6")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Try Again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            id: retryArea
            anchors.fill: parent
            onClicked: root.tryAgain()
        }
    }
}
