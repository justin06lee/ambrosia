import QtQuick
import Ambrosia

// Device Management Work or School Sign-In pane (ADxE_RequestUsername, 480x146).
// Pixel-matched against macOS 26 ConfigurationProfilesUI.framework (ADxE_RequestUsername.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string emailAddress: ""

    signal submitted(string email)
    signal learnMoreClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderText: dark ? "#9e9e9e" : "#767676"
    readonly property color linkColor: dark ? "#419cff" : "#0068da"

    Text {
        x: 18
        y: 17
        width: 444
        text: "Sign in to a Work or School Account"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (20, 41, 440x24)
    Rectangle {
        x: 19
        y: 40
        width: 442
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.emailAddress.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "Email address"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.emailAddress
            onTextEdited: root.emailAddress = text
            onAccepted: root.submitted(root.emailAddress)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 18
        y: 73
        width: 444
        wrapMode: Text.WordWrap
        text: "Your email address will be sent to Apple to check device management\nenrollment eligibility."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.labelText
    }

    Text {
        x: 120.5
        y: 111
        width: 239
        horizontalAlignment: Text.AlignHCenter
        text: "Learn more about device management…"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.linkColor

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreClicked()
        }
    }
}
