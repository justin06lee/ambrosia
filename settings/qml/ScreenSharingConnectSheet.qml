import QtQuick
import Ambrosia

// Screen Sharing Connect To sheet (SSConnectionAddressViewController, 430x104).
// Pixel-matched against macOS 26 ScreenSharing.framework (SSConnectionAddressViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string hostAddress: ""

    signal cancelled()
    signal connectClicked(string address)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderText: dark ? "#9e9e9e" : "#767676"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18
        y: 23
        width: 77.5
        text: "Connect To:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTokenField bezel draws 1pt outside AppKit frame (101.5, 20, 308.5x22)
    Rectangle {
        x: 100.5
        y: 19
        width: 310.5
        height: 24
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.hostAddress.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "Hostname or Apple Account"
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.placeholderText
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.hostAddress
            onTextEdited: root.hostAddress = text
            onAccepted: root.connectClicked(root.hostAddress)
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 256.5
        y: 64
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
        x: 334.5
        y: 64
        width: 75.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Connect"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.connectClicked(root.hostAddress) }
    }
}
