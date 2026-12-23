import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app SelectSourceItemView.nib (156x164)
// Selectable migration source card with device illustration, status badges, and label.
Item {
    id: root
    implicitWidth: 156
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string titleText: "DNL"
    property bool showLeftBadge: true
    property bool showRightBadge: true
    property bool selected: true

    signal clicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cardBorder: dark ? "#4d4c4c" : "#cfcfcf"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Rectangle {
        x: 3
        y: 3
        width: 150
        height: 158
        radius: 10
        color: root.selected ? root.cardFill : "transparent"
        border.width: root.selected ? 1 : 0
        border.color: root.cardBorder

        // Original Ambrosia compact desktop mini icon (offset by -3, -3 -> x=27, y=16)
        Canvas {
            x: 27
            y: 16
            width: 96
            height: 96
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.antialiasing = true

                var topG = ctx.createLinearGradient(12, 24, 84, 44)
                topG.addColorStop(0, "#d2d4d8")
                topG.addColorStop(0.5, "#eef0f2")
                topG.addColorStop(1, "#cfd1d5")
                ctx.fillStyle = topG
                ctx.beginPath()
                ctx.moveTo(22, 28)
                ctx.lineTo(74, 28)
                ctx.quadraticCurveTo(84, 28, 86, 40)
                ctx.lineTo(86, 46)
                ctx.lineTo(10, 46)
                ctx.lineTo(10, 40)
                ctx.quadraticCurveTo(12, 28, 22, 28)
                ctx.closePath()
                ctx.fill()

                var frontG = ctx.createLinearGradient(10, 0, 86, 0)
                frontG.addColorStop(0, "#aeb1b6")
                frontG.addColorStop(0.18, "#e6e8eb")
                frontG.addColorStop(0.5, "#d8dade")
                frontG.addColorStop(0.82, "#e8eaed")
                frontG.addColorStop(1, "#9ea1a6")
                ctx.fillStyle = frontG
                ctx.beginPath()
                ctx.moveTo(10, 40)
                ctx.lineTo(86, 40)
                ctx.lineTo(86, 62)
                ctx.quadraticCurveTo(86, 68, 79, 68)
                ctx.lineTo(17, 68)
                ctx.quadraticCurveTo(10, 68, 10, 62)
                ctx.closePath()
                ctx.fill()

                ctx.fillStyle = "#2b2d30"
                ctx.fillRect(25, 56, 2.2, 6)
                ctx.fillRect(34, 56, 2.2, 6)
                ctx.beginPath()
                ctx.arc(68, 59, 1.8, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        // Original Ambrosia 32x32 caution badge component
        component CautionBadge: Canvas {
            width: 32
            height: 32
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.antialiasing = true
                var g = ctx.createLinearGradient(0, 3, 0, 29)
                g.addColorStop(0, "#ffd84d")
                g.addColorStop(1, "#e6a800")
                ctx.fillStyle = g
                ctx.strokeStyle = "#f4f4f4"
                ctx.lineWidth = 2.0
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(16, 3.5)
                ctx.lineTo(29, 27.5)
                ctx.lineTo(3, 27.5)
                ctx.closePath()
                ctx.fill()
                ctx.stroke()

                ctx.fillStyle = "#ffffff"
                ctx.fillRect(14.7, 10.5, 2.6, 9.0)
                ctx.beginPath()
                ctx.arc(16, 23.0, 1.6, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        CautionBadge {
            visible: root.showLeftBadge
            x: 22
            y: 77
        }

        CautionBadge {
            visible: root.showRightBadge
            x: 96
            y: 83
        }

        Text {
            x: 6
            y: 113
            width: 138
            height: 16
            text: root.titleText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.clicked()
        }
    }
}
