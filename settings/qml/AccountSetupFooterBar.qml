// macOS 26 Account Setup footer bar — pixel-matched to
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
    property bool signInEnabled: false

    signal cancelClicked()
    signal signInClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Cancel button
    Rectangle {
        x: 186
        y: 25
        width: 90
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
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
        radius: 6
        color: root.signInEnabled
            ? (signInMa.pressed ? (root.dk ? "#3c3c3c" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3"))
            : (root.dk ? "#262626" : "#ececec")

        Text {
            anchors.centerIn: parent
            text: "Sign In"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.signInEnabled
                ? (root.dk ? "#fafafa" : "#060606")
                : (root.dk ? "#5c5c5c" : "#afafaf")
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
