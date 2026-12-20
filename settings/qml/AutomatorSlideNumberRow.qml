import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string slideText: "1"
    property bool lastSlide: false

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dk ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dk ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepFill: dk ? "#3b3a3a" : "#efefef"
    readonly property color stepDivider: dk ? "#5b5b5b" : "#d5d5d5"
    readonly property color stepArrow: dk ? "#b6b6b6" : "#6c6c6c"
    readonly property color cbOffFill: dk ? "#403f3f" : "#ebebeb"
    readonly property color cbOnFill: dk ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbTickInk: dk ? "#e5e5e5" : "#262626"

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
        font.weight: Font.DemiBold
        color: root.labelInk
        renderType: Text.QtRendering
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
            renderType: Text.QtRendering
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
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
