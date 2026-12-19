import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 658
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property bool springLoadingEnabled: true
    property int delayIndex: 2 // 0..10 (11 ticks)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color cbOffFill: dk ? "#343434" : "#dedede"
    readonly property color cbOnFill: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTickInk: dk ? "#e1e1e1" : "#202020"
    readonly property color trackLeft: dk ? "#515151" : "#bfbfbf"
    readonly property color trackRight: dk ? "#343434" : "#dedede"
    readonly property color tickFill: dk ? "#565656" : "#b6b6b6"

    onDkChanged: cbTick.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 20
        y: 5
        width: 16
        height: 16
        radius: 5
        color: root.springLoadingEnabled ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: cbTick
            anchors.fill: parent
            visible: root.springLoadingEnabled
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 4.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.springLoadingEnabled = !root.springLoadingEnabled
        }
    }

    Text {
        x: 42.5
        y: 5.5
        text: "Spring-loading delay:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    // 11-tick slider (track x: 180..632.5, y: 9, h: 6)
    Item {
        id: sliderBox
        x: 180
        y: 4
        width: 452.5
        height: 18

        property real knobCenterX: 9.25 + (root.delayIndex / 10.0) * 433.5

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
                x: 8.25 + index * 43.35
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
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var t = Math.max(0, Math.min(1, (mx - 9.25) / 433.5))
                root.delayIndex = Math.round(t * 10)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }

    Text {
        x: 173.5
        y: 22.5
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Text {
        x: 636.5 - implicitWidth
        y: 22.5
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
