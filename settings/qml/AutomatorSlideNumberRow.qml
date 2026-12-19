import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string slideText: ""
    property bool lastSlide: false

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"
    readonly property color stepFill: dk ? "#303030" : "#e3e3e3"
    readonly property color stepDivider: dk ? "#505050" : "#c3c3c3"
    readonly property color stepArrow: dk ? "#a2a2a2" : "#727272"
    readonly property color cbOffFill: dk ? "#343434" : "#dedede"
    readonly property color cbOnFill: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTickInk: dk ? "#e1e1e1" : "#202020"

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
        y: 15.5
        text: "Number:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 62.5
        y: 9
        width: 44
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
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
        y: 9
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
        y: 15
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
        y: 15.5
        text: "Last slide"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
