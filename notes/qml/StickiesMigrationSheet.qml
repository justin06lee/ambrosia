import QtQuick
import Ambrosia

// Stickies.app Migration progress sheet (SNMigrationWindowController, 480x129).
// Pixel-matched against macOS 27.3 Stickies.app (SNMigrationWindowController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 129
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Migrating Stickies..."
    property real progress: 0.01

    signal cancelled()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20
        y: 20
        width: 440
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Horizontal progress bar (20, 51, 440x8)
    Rectangle {
        id: track
        x: 20
        y: 51
        width: 440
        height: 8
        radius: 4
        color: root.trackBorder

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
                height: parent.height
                radius: 3.5
                color: "#aaaaaa"
            }
        }
    }

    // Cancel button (380, 85, 80x24)
    Rectangle {
        x: 380
        y: 85
        width: 80
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
