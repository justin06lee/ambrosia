import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 658
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int speedIndex: 10 // 0..10 (11 ticks)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color trackLeft: dark ? "#505050" : "#bababa"
    readonly property color trackRight: dark ? "#343434" : "#dedede"
    readonly property color tickFill: dark ? "#505050" : "#b5b5b5"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20.5
        y: 5.5
        text: "Double-click speed:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    // 11-tick slider (track x: 150..634.5, y: 9, h: 6)
    Item {
        id: sliderBox
        x: 150
        y: 4
        width: 484.5
        height: 18

        property real knobCenterX: 9.25 + (root.speedIndex / 10.0) * 465.5

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 6
            radius: 3
            color: root.trackRight
        }

        Rectangle {
            x: 0
            y: 5
            width: Math.max(6, Math.min(parent.width, sliderBox.knobCenterX))
            height: 6
            radius: 3
            color: root.trackLeft
        }

        Repeater {
            model: 11
            Rectangle {
                x: 8.25 + index * 46.55
                y: 13.75
                width: 2
                height: 2
                radius: 1
                color: root.tickFill
            }
        }

        Rectangle {
            x: sliderBox.knobCenterX - 9.5
            y: 0.5
            width: 19
            height: 15
            radius: 7.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var t = Math.max(0, Math.min(1, (mx - 9.25) / 465.5))
                root.speedIndex = Math.round(t * 10)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }

    Text {
        x: 145.5
        y: 22.5
        text: "Slow"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 637.5 - implicitWidth
        y: 22.5
        text: "Fast"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }
}
