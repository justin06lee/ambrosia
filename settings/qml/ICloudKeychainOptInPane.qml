import QtQuick
import Ambrosia

// Setup Assistant iCloud Keychain opt-in pane (iCDPKeychainOptInView-view-773x103, 773x103pt).
// Measured against macOS 26 CoreServices iCDPKeychainOptInView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 773
    implicitHeight: 103
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool useICloudKeychain: true

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color radioText: dark ? "#dddddd" : "#262626"
    readonly property color radioUnchecked: dark ? "#343434" : "#dedede"
    readonly property color radioChecked: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDot: dark ? "#e1e1e1" : "#202020"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Would you like to use iCloud Keychain on this Mac?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    component KeychainRadio: Item {
        id: kr
        property string label: ""
        property bool selected: false
        signal picked()

        x: 0
        width: 220
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: kr.selected ? root.radioChecked : root.radioUnchecked

            Rectangle {
                visible: kr.selected
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDot
            }
        }

        Text {
            x: 22.5
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: kr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: kr.picked()
        }
    }

    KeychainRadio {
        y: 36
        label: "Use iCloud Keychain"
        selected: root.useICloudKeychain
        onPicked: root.useICloudKeychain = true
    }

    KeychainRadio {
        y: 67
        label: "Set up later"
        selected: !root.useICloudKeychain
        onPicked: root.useICloudKeychain = false
    }
}
