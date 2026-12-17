import QtQuick
import Ambrosia

// Screen Sharing Curtain Lock Message sheet (SSCurtainMessageWindow, 481x102).
// Pixel-matched against macOS 26 ScreenSharing.framework (SSCurtainMessageWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 481
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string lockMessage: ""

    signal cancelClicked()
    signal okClicked(string message)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderColor: dark ? "#6f6f6f" : "#9c9c9c"

    Text {
        x: 20; y: 24.5; width: 95
        text: "Lock Message:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 117.5; y: 19; width: 344.5; height: 27; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.lockMessage; onTextChanged: root.lockMessage = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
            Text {
                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "Message to display"
                font.family: Theme.uiFont; font.pixelSize: 13; color: root.placeholderColor
            }
        }
    }

    Rectangle {
        x: 309; y: 59; width: 70; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 391; y: 59; width: 70; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked(root.lockMessage) }
    }
}
