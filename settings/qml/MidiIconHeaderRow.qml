import QtQuick
import Ambrosia

// Audio MIDI Setup MIDI Icon View Section Header Row (MIDIIconViewHeader.nib, 490x30).
// Pixel-matched against macOS 27.3 Golden Gate Audio MIDI Setup.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 490
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string sectionTitle: "Label"
    property string itemCountText: "Num Items"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Leading 22x22 icon host (matches nib NSImageView at x=2, y=4)
    Item {
        id: iconHost
        x: 2
        y: 4
        width: 22
        height: 22
    }

    Text {
        x: 28
        y: 7
        width: 390
        height: 16
        text: root.sectionTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 422.5
        y: 7
        width: 65.5
        height: 16
        text: root.itemCountText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
