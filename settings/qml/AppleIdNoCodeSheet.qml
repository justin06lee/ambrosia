import QtQuick
import Ambrosia

// Apple Account 2FA Didn't Get a Code sheet (AKNoCodeReceived, 440x136).
// Pixel-matched against macOS 27.3 Golden Gate AuthKitUI.framework (AKNoCodeReceived.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 440
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal otherOptionsClicked()
    signal cancelClicked()
    signal sendAnotherCodeClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color accentFill: dark ? "#353333" : "#ebebeb"

    Text {
        x: 20; y: 20; width: 400
        text: "Didn’t Get a Code?"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 20; y: 44; width: 400
        text: "If you didn’t get a code, you can send another code to another device signed in with your Apple ID."
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText
    }

    Rectangle {
        x: 20; y: 92; width: 109.5; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Other Options"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.otherOptionsClicked() }
    }

    Rectangle {
        x: 201; y: 92; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 279; y: 92; width: 141; height: 24; radius: 7; color: root.accentFill
        Text { anchors.centerIn: parent; text: "Send another Code"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.sendAnotherCodeClicked() }
    }
}
