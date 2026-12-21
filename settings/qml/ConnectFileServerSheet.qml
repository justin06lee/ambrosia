import QtQuick
import Ambrosia

// Setup Assistant Connect to File Server / Time Machine sheet (ConnectOtherServer, 437x138).
// Pixel-matched against macOS 27.3 Setup Assistant.app (ConnectOtherServer.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 437
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string serverAddress: ""
    property bool actionsEnabled: true
    property bool connectEnabled: true

    signal cancelled()
    signal connectClicked(string address)

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderText: dark ? "#9e9e9e" : "#777777"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnText: dark ? "#5a5959" : "#bdbdbd"

    Text {
        x: 18
        y: 20
        width: 401
        text: "Enter the address of a file server or Time Machine backup."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    // NSTextField bezel 1pt outside (20, 47, 397x24)
    Rectangle {
        x: 19
        y: 46
        width: 399
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.serverAddress.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "smb://Server/ShareName"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverAddress
            onTextEdited: root.serverAddress = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 254
        y: 94
        width: 75.5
        height: 24
        radius: 6
        color: root.actionsEnabled ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.actionsEnabled ? root.btnText : root.disBtnText
        }
        MouseArea { anchors.fill: parent; enabled: root.actionsEnabled; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 341.5
        y: 94
        width: 75.5
        height: 24
        radius: 6
        color: (root.actionsEnabled && (root.connectEnabled || root.serverAddress.length > 0)) ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Connect"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: (root.actionsEnabled && (root.connectEnabled || root.serverAddress.length > 0)) ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.actionsEnabled && (root.connectEnabled || root.serverAddress.length > 0)
            onClicked: root.connectClicked(root.serverAddress)
        }
    }
}
