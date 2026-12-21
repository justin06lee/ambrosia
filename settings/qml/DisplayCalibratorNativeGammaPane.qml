import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 328
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property real gammaValue: 2.2
    readonly property real minGamma: 1.0
    readonly property real maxGamma: 3.5
    signal gammaEdited(real gamma)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"
    readonly property color trackLeft: dk ? "#565454" : "#c5c5c5"
    readonly property color trackRight: dk ? "#393838" : "#e6e6e6"
    readonly property color tickCol: dk ? "#5a5959" : "#bdbdbd"

    readonly property real frac: Math.max(0, Math.min(1, (gammaValue - minGamma) / (maxGamma - minGamma)))

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 21
        width: 392
        text: "This step is used to determine the gamma of the display's native\nluminance response curve."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 57
        width: 396
        text: "Move the slider until the grey shape in the middle matches the\nbackground as much as possible.  It may help to squint or sit back from\nthe display."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    // Slider track + ticks + pill knob
    Item {
        id: sliderArea
        x: 150
        y: 242
        width: 120
        height: 20

        // Unfilled right track
        Rectangle {
            x: 0
            y: 5
            width: 120
            height: 6
            radius: 3
            color: root.trackRight
        }

        // Filled left track
        Rectangle {
            x: 0
            y: 5
            width: Math.max(6, Math.min(120, Math.round(root.frac * 100) + 10))
            height: 6
            radius: 3
            color: root.trackLeft
        }

        // 6 tick dots at x = 9, 29, 49, 69, 89, 109 (pane x = 159..259), y = 14 (pane y = 261)
        Repeater {
            model: 6
            Rectangle {
                x: 9 + index * 20
                y: 14
                width: 2
                height: 2
                radius: 1
                color: root.tickCol
            }
        }

        // White pill knob (20x12, radius 6)
        Rectangle {
            x: Math.round(root.frac * 100)
            y: 2
            width: 20
            height: 12
            radius: 6
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 10) / 100.0))
                var g = Math.round((root.minGamma + f * (root.maxGamma - root.minGamma)) * 20) / 20
                root.gammaValue = g
                root.gammaEdited(g)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }

    Text {
        x: 151
        y: 263
        text: "1.0"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Text {
        x: 254
        y: 263
        text: "3.5"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 295
        width: 380
        horizontalAlignment: Text.AlignRight
        text: "After you have done this step, click the Continue button."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        renderType: Text.QtRendering
    }
}
