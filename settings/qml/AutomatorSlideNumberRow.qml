import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property string slideText: "1"
    property bool lastSlide: false

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color cbInk: dk ? "#dedddd" : "#272727"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color stepFill: dk ? "#353333" : "#ebebeb"
    readonly property color stepDivider: dk ? "#514f4f" : "#cbcbcb"
    readonly property color stepArrow: dk ? "#a4a3a3" : "#767676"
    readonly property color cbOffFill: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dk ? "#434141" : "#dbdbdb"
    readonly property color cbTickInk: dk ? "#e3e2e2" : "#212121"

    onDkChanged: {
        stepCanvas.requestPaint()
        lastTick.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 10.5
        y: 14.5
        text: "Number:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 62.5
        y: 8
        width: 44
        height: 25
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.slideText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            clip: true
            selectByMouse: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.slideText = text
        }
    }

    // Two-tone vertical stepper (20x24, r: 6)
    Rectangle {
        x: 113.5
        y: 8.5
        width: 20
        height: 24
        radius: 6
        color: root.stepFill

        Rectangle {
            x: 3
            y: 11.5
            width: 14
            height: 1
            color: root.stepDivider
        }

        Canvas {
            id: stepCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.stepArrow
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.2)
                ctx.lineTo(10.0, 4.4)
                ctx.lineTo(13.8, 8.2)
                ctx.moveTo(6.2, 15.8)
                ctx.lineTo(10.0, 19.6)
                ctx.lineTo(13.8, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var n = parseInt(root.slideText, 10)
                root.slideText = String(isNaN(n) ? 1 : n + 1)
            }
        }

        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var n = parseInt(root.slideText, 10)
                root.slideText = String(isNaN(n) ? 1 : Math.max(1, n - 1))
            }
        }
    }

    Rectangle {
        x: 141.5
        y: 14
        width: 14
        height: 14
        radius: 4.5
        color: root.lastSlide ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: lastTick
            anchors.fill: parent
            visible: root.lastSlide
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 7.2)
                ctx.lineTo(6.0, 9.6)
                ctx.lineTo(10.5, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.lastSlide = !root.lastSlide
        }
    }

    Text {
        x: 160
        y: 14.5
        text: "Last slide"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.cbInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}
