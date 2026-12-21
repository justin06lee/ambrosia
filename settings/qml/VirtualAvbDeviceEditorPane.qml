// macOS 27.3 Audio MIDI Setup Virtual AVB Device editor pane — pixel-matched to
// Audio MIDI Setup VAVBEditorStoryboard editVAVBDevice (512x456) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 512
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color divColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
        width: 270
        height: 16
        text: root.interfaceName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 468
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

    // Divider line (12,50.5 488x1)
    Rectangle {
        x: 12
        y: 50.5
        width: 488
        height: 1
        color: root.divColor
    }

    // Setup explanation lines
    Text {
        x: 20
        y: 60
        width: 472
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "This virtual AVB device needs additional configuration in order to be used for audio on this Mac.\nRun the AVB Setup Assistant to configure the entities that you would like to use with your connection. You need at least one other AVB device on your network to use with this Mac."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Run AVB Setup Assistant... button (163.5,148 185x24)
    Rectangle {
        x: 163.5
        y: 148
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
        y: 200
        width: 472
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "Advanced AVB device configuration and stream options can be configured using the AVB Configuration Utility."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Configure AVB Device... (74.5,256 167.5x24)
    Rectangle {
        x: 74.5
        y: 256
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

    // Connect Device Streams... (254,256 184x24)
    Rectangle {
        x: 254
        y: 256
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
        y: 388
        width: 472
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "This Virtual AVB Device cannot be modified on this Mac because it has been acquired by a remote device. Any configuration changes must be made on that device."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }
}
