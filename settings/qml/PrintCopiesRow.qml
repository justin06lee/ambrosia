// macOS 27.3 Print Dialog Copies row — pixel-matched to PMCopies-view-478x30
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
    property int copies: 1
    property int minCopies: 1
    property int maxCopies: 999

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepEnFill: dark ? "#353333" : "#ebebeb"
    readonly property color stepDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepRuleTop: dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepRuleBot: dark ? "#484646" : "#d5d5d5"
    readonly property color chevEnColor: dark ? "#b5b5b5" : "#5c5c5c"
    readonly property color chevDisColor: dark ? "#929191" : "#727272"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 80
        height: 16
        text: "Copies"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Copies numeric field (378,3 60x24 -> outer 1pt border 377,2 62x26, r: 7)
    Rectangle {
        x: 377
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
            text: String(root.copies)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            validator: IntValidator { bottom: root.minCopies; top: root.maxCopies }
            onTextEdited: {
                var v = parseInt(text, 10)
                if (!isNaN(v)) root.copies = Math.max(root.minCopies, Math.min(root.maxCopies, v))
            }
        }
    }

    // macOS 26 NSStepper (446,3 20x24, r: 6, independent top/bottom enabled fills)
    Canvas {
        id: copiesStepper
        x: 446
        y: 3
        width: 20
        height: 24
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var canUp = root.copies < root.maxCopies
            var canDown = root.copies > root.minCopies

            // Clip to rounded capsule r=6
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 6, 6)
            ctx.clip()

            // Top half (0..11.5)
            ctx.fillStyle = canUp ? root.stepEnFill : root.stepDisFill
            ctx.fillRect(0, 0, width, 11.5)
            // Bottom half (12.5..24)
            ctx.fillStyle = canDown ? root.stepEnFill : root.stepDisFill
            ctx.fillRect(0, 12.5, width, 11.5)
            // Center 1pt split rule (y=11.5..12.5)
            ctx.fillStyle = root.stepRuleTop
            ctx.fillRect(0, 11.5, width, 0.5)
            ctx.fillStyle = root.stepRuleBot
            ctx.fillRect(0, 12.0, width, 0.5)
            ctx.restore()

            // Up chevron
            ctx.strokeStyle = canUp ? root.chevEnColor : root.chevDisColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(6.5, 7.6)
            ctx.lineTo(10.0, 4.1)
            ctx.lineTo(13.5, 7.6)
            ctx.stroke()

            // Down chevron
            ctx.strokeStyle = canDown ? root.chevEnColor : root.chevDisColor
            ctx.beginPath()
            ctx.moveTo(6.5, 16.4)
            ctx.lineTo(10.0, 19.9)
            ctx.lineTo(13.5, 16.4)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { copiesStepper.requestPaint() }
            function onCopiesChanged() { copiesStepper.requestPaint() }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            onClicked: if (root.copies < root.maxCopies) root.copies += 1
        }
        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            onClicked: if (root.copies > root.minCopies) root.copies -= 1
        }
    }
}
