import QtQuick
import Ambrosia

// Feedback Assistant empty detail state pane (FBANoResponseViewController, 785x468).
// Pixel-matched against macOS 26 Feedback Assistant.app (FBANoResponseViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 785
    implicitHeight: 468
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark

    signal newFeedbackClicked()

    readonly property color mutedText: dark ? "#808080" : "#8b8b8b"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 299.5
        y: 193
        width: 186
        horizontalAlignment: Text.AlignHCenter
        text: "No Feedback Selected"
        font.family: Theme.uiFont
        font.pixelSize: 18
        color: root.mutedText
    }

    Rectangle {
        x: 335.5
        y: 222
        width: 114
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "New Feedback"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.newFeedbackClicked() }
    }
}
