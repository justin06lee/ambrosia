import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Logout Retry Action Bar — pixel-matched to LogoutInterrupt-view-643x30 (643x30pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal cancelled()
    signal tryAgain()

    width: 643
    height: 30
    implicitWidth: 643
    implicitHeight: 30
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 0
        y: 3
        width: 108
        height: 24
        radius: 6
        color: cancelArea.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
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
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Try Again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: retryArea
            anchors.fill: parent
            onClicked: root.tryAgain()
        }
    }
}
