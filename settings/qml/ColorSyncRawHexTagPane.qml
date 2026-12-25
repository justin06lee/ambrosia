import QtQuick
import Ambrosia

// ColorSync Utility ICC Raw Hex Tag Inspector pane (AnyTag.nib, 621x300).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 621
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string offsetText: ""
    property string hexText: ""
    property string asciiText: ""

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color gutterFill: dk ? "#1a1a1a" : "#e6e6e6"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#9c9b9b" : "#666666"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left byte-offset gutter (x=20, w=78)
    Rectangle {
        x: 20
        y: 0
        width: 78
        height: parent.height
        color: root.gutterFill
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 4
            text: root.offsetText
            font.family: Theme.monoFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textMuted
            horizontalAlignment: Text.AlignRight
            renderType: Text.NativeRendering
        }
    }

    // Center hexadecimal byte view (x=106, w=365)
    Rectangle {
        x: 106
        y: 0
        width: 365
        height: parent.height
        color: root.wellFill
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 4
            text: root.hexText
            font.family: Theme.monoFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            renderType: Text.NativeRendering
        }
    }

    // Right ASCII column view (x=471, w=133; leaves 17pt scroller gutter at x=604..621)
    Rectangle {
        x: 471
        y: 0
        width: 133
        height: parent.height
        color: root.wellFill
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 4
            text: root.asciiText
            font.family: Theme.monoFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            renderType: Text.NativeRendering
        }
    }
}
