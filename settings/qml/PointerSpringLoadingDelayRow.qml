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
    property bool matchNib: false
    property bool springLoadingEnabled: true
    property int delayIndex: 2 // 0..10 (11 ticks)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbOffFill: dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: matchNib ? (dark ? "#3e3e3e" : "#d4d4d4") : "#017aff"
    readonly property color cbTickInk: matchNib ? (dark ? "#e3e2e2" : "#212121") : "#ffffff"
    readonly property color trackLeft: dark ? "#505050" : "#bababa"
    readonly property color trackRight: dark ? "#343434" : "#dedede"
    readonly property color tickFill: dark ? "#505050" : "#b5b5b5"

    onDarkChanged: cbTick.requestPaint()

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
                if (!ctx) return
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
        x: 42
        y: 5
        text: "Spring-loading delay:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    // 11-tick slider (track x: 179.5..633, y: 9, h: 6)
    Item {
        id: sliderBox
        x: 179.5
        y: 4
        width: 453.5
        height: 18

        property real knobCenterX: 10.0 + (root.delayIndex / 10.0) * 433.5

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
                x: 9.0 + index * 43.35
                y: 13.5
                width: 2
                height: 2
                radius: 1
                color: root.tickFill
            }
        }

        Rectangle {
            x: sliderBox.knobCenterX - 10
            y: 0
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var t = Math.max(0, Math.min(1, (mx - 10.0) / 433.5))
                root.delayIndex = Math.round(t * 10)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }

    Text {
        x: 173
        y: 22
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 638 - implicitWidth
        y: 22
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }
}
