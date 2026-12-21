// macOS 27.3 Account Setup footer bar — pixel-matched to
// ACUIAccountSetupViewController-view-405x69 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 69
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool signInEnabled: false

    signal cancelClicked()
    signal signInClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Cancel button
    Rectangle {
        x: 186
        y: 25
        width: 90
        height: 24
        radius: 7
        color: cancelMa.pressed
            ? (root.dk ? "#454444" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Sign In button (disabled by default)
    Rectangle {
        x: 295
        y: 25
        width: 90
        height: 24
        radius: 7
        color: root.signInEnabled
            ? (signInMa.pressed ? (root.dk ? "#454444" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb"))
            : (root.dk ? "#2d2b2b" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: "Sign In"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.signInEnabled
                ? (root.dk ? "#e5e5e5" : "#303030")
                : (root.dk ? "#6f6e6e" : "#9a9a9a")
            renderType: Text.QtRendering
        }

        MouseArea {
            id: signInMa
            anchors.fill: parent
            enabled: root.signInEnabled
            onClicked: root.signInClicked()
        }
    }
}
