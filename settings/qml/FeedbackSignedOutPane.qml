// FeedbackSignedOutPane.qml — macOS 27.3 Feedback Assistant Signed Out placeholder view
// Nib: Feedback Assistant.app/FBASignedOutViewController-view-480x272 (480x272)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#ffffff"

    property string message: "Sign In to View Feedback"

    Text {
        x: 160; y: 128; width: 160.5; height: 16
        text: root.message
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#808080" : "#919191"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
