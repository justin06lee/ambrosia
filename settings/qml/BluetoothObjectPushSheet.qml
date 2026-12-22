import QtQuick
import Ambrosia 1.0

// macOS 27.3 IOBluetoothUI.framework IOBluetoothObjectPush.nib (352x140)
// Bluetooth OBEX file transfer progress sheet.
Item {
    id: root
    implicitWidth: 352
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "Sending file \"file.foo\" to \"recipient\". - Do not loc\n12345"
    property real progress: 0.0
    property string transferredLabel: "Transferred:"
    property string transferredValue: "2.6 MB of 10 MB - Do not loc"
    property string remainingLabel: "Time remaining:"
    property string remainingValue: "6 seconds - Do not loc"
    property string stopText: "Stop"

    signal stopped()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color barRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 83
        y: 17
        width: 251
        height: 44
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    // Progress bar (21, 78, 245x6): nested 0.5pt rim + track + #aaaaaa cap
    Rectangle {
        x: 21
        y: 78
        width: 245
        height: 6
        radius: 3
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.barTrack
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 2.5
                color: root.barFill
            }
        }
    }

    // Small Stop button (274, 69, 57x20, r=5)
    Rectangle {
        x: 274
        y: 69
        width: 57
        height: 20
        radius: 5
        color: stopMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.stopText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: stopMa
            anchors.fill: parent
            onClicked: root.stopped()
        }
    }

    Text {
        x: 19
        y: 96
        width: 88
        height: 14
        text: root.transferredLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 107
        y: 96
        width: 226
        height: 14
        text: root.transferredValue
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 19
        y: 114
        width: 88
        height: 14
        text: root.remainingLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 107
        y: 114
        width: 226
        height: 14
        text: root.remainingValue
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
}
