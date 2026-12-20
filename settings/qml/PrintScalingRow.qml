// macOS 27.3 Print Dialog Scaling row — pixel-matched to PMScaling-view-478x30
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int scalePercent: 100
    property int minScale: 1
    property int maxScale: 10000

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepEnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color stepDisFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color stepRule: dark ? "#5b5b5b" : "#d5d5d5"
    readonly property color chevEnColor: dark ? "#b4b4b4" : "#6b6b6b"
    readonly property color chevDisColor: dark ? "#8e8d8d" : "#a0a0a0"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 90
        height: 16
        text: "Scaling"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Scaling percentage field (381,2 62x26, r: 7)
    Rectangle {
        x: 381
        y: 2
        width: 62
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 16
            text: root.scalePercent + "%"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            onEditingFinished: {
                var v = parseInt(text.replace("%", ""), 10)
                if (!isNaN(v)) root.scalePercent = Math.max(root.minScale, Math.min(root.maxScale, v))
            }
        }
    }

    // macOS 26 NSStepper (446,3 20x24, r: 6)
    Canvas {
        id: scaleStepper
        x: 446
        y: 3
        width: 20
        height: 24
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var canUp = root.scalePercent < root.maxScale
            var canDown = root.scalePercent > root.minScale

            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 6, 6)
            ctx.clip()

            ctx.fillStyle = canUp ? root.stepEnFill : root.stepDisFill
            ctx.fillRect(0, 0, width, 12)
            ctx.fillStyle = canDown ? root.stepEnFill : root.stepDisFill
            ctx.fillRect(0, 12, width, 12)
            // Inset center 1pt divider (x=3.5..16.5, y=11.5..12.5)
            ctx.fillStyle = root.stepRule
            ctx.fillRect(3.5, 11.5, 13, 1.0)
            ctx.restore()

            ctx.strokeStyle = canUp ? root.chevEnColor : root.chevDisColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(6.5, 7.6)
            ctx.lineTo(10.0, 4.1)
            ctx.lineTo(13.5, 7.6)
            ctx.stroke()

            ctx.strokeStyle = canDown ? root.chevEnColor : root.chevDisColor
            ctx.beginPath()
            ctx.moveTo(6.5, 16.4)
            ctx.lineTo(10.0, 19.9)
            ctx.lineTo(13.5, 16.4)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { scaleStepper.requestPaint() }
            function onScalePercentChanged() { scaleStepper.requestPaint() }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            onClicked: if (root.scalePercent < root.maxScale) root.scalePercent += 1
        }
        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            onClicked: if (root.scalePercent > root.minScale) root.scalePercent -= 1
        }
    }
}
