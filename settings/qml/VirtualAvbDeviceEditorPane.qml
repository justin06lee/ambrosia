// macOS 26 Audio MIDI Setup Virtual AVB Device editor pane — pixel-matched to
// Audio MIDI Setup_VAVBEditorStoryboard_editVAVBDevice-view-512x456 (1124x456) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 1124
    implicitHeight: 456
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string interfaceName: "Interface Name"

    signal helpRequested()
    signal runSetupAssistant()
    signal configureAvbDevice()
    signal connectDeviceStreams()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color divColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#e4e4e4" : "#222222"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top row: Network Interface Name: Interface Name + ? button
    Text {
        x: 20
        y: 20
        width: 155
        height: 16
        text: "Network Interface Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 180
        y: 20
        width: 300
        height: 16
        text: root.interfaceName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 1080
        y: 20
        width: 24
        height: 24
        radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont; font.pixelSize: 14; color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpRequested() }
    }

    // Divider line (20,50.5 1084x1)
    Rectangle {
        x: 20
        y: 50.5
        width: 1084
        height: 1
        color: root.divColor
    }

    // Setup explanation lines
    Text {
        x: 20
        y: 60
        width: 1084
        height: 16
        text: "This virtual AVB device needs additional configuration in order to be used for audio on this Mac."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20
        y: 76
        width: 1084
        height: 16
        text: "Run the AVB Setup Assistant to configure the entities that you would like to use with your connection. You need at least one other AVB device on your network to use with this Mac."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Run AVB Setup Assistant... button (469.5,100 185x24)
    Rectangle {
        x: 469.5
        y: 100
        width: 185
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Run AVB Setup Assistant..."
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.runSetupAssistant() }
    }

    // Advanced section
    Text {
        x: 20
        y: 152
        width: 1084
        height: 16
        text: "Advanced AVB device configuration and stream options can be configured using the AVB Configuration Utility."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Configure AVB Device... (171,192 167.5x24)
    Rectangle {
        x: 171
        y: 192
        width: 167.5
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Configure AVB Device..."
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.configureAvbDevice() }
    }

    // Connect Device Streams... (350.5,192 184x24)
    Rectangle {
        x: 350.5
        y: 192
        width: 184
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Connect Device Streams..."
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.connectDeviceStreams() }
    }

    // Bottom acquired-state notice
    Text {
        x: 20
        y: 420
        width: 1084
        height: 16
        text: "This Virtual AVB Device cannot be modified on this Mac because it has been acquired by a remote device. Any configuration changes must be made on that device."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }
}
