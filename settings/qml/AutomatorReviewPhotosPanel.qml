// AutomatorReviewPhotosPanel.qml — macOS 27.3 Automator Review Photos floating review window
// Nib: Review Photos.action/floatingReviewWindow.nib (522x621)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 522
    implicitHeight: 621
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string filenameText: ""
    property string currentIndexText: "1"
    property string totalCountText: "1000"

    signal rotateLeftClicked()
    signal rotateRightClicked()
    signal stopClicked()
    signal skipClicked()
    signal rejectClicked()
    signal approveClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardBtnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardBtnPressed: dark ? "#4c4b4b" : "#d8d8d8"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"

    color: bgColor

    component SmallField: Canvas {
        id: sf
        property string value: ""
        property bool centered: false
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 5.5, 5.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { sf.requestPaint() }
        }
        Text {
            x: sf.centered ? 0 : 6
            width: sf.centered ? parent.width : parent.width - 12
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: sf.centered ? Text.AlignHCenter : Text.AlignLeft
            text: sf.value
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
        }
    }

    component RotateEmblem: Canvas {
        property bool clockwise: false
        width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Curved arrow arc
            ctx.strokeStyle = root.dark ? "#8b8b8b" : "#707070"
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            ctx.beginPath()
            if (clockwise) {
                ctx.arc(17, 16, 11, -Math.PI * 0.65, Math.PI * 0.35)
            } else {
                ctx.arc(15, 16, 11, -Math.PI * 0.35, -Math.PI * 1.35, true)
            }
            ctx.stroke()
            // Tilted mini photo card
            ctx.save()
            ctx.translate(clockwise ? 18 : 14, 17)
            ctx.rotate(clockwise ? 0.38 : -0.38)
            ctx.fillStyle = "#f2f2f2"
            ctx.strokeStyle = "#888888"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(-8, -6.5, 16, 13, 1.5, 1.5)
            ctx.fill()
            ctx.stroke()
            var g = ctx.createLinearGradient(-6, -4.5, 6, 4.5)
            g.addColorStop(0.0, "#7ec3e8")
            g.addColorStop(1.0, "#c8906e")
            ctx.fillStyle = g
            ctx.fillRect(-6, -4.5, 12, 9)
            ctx.restore()
        }
        Connections {
            target: root
            function onDarkChanged() { parent.requestPaint() }
        }
    }

    // Recessed photo preview bezel (top + bottom horizontal groove rails matching AppKit _NSImageBezelView)
    Canvas {
        id: bezelFrame
        x: 17; y: 17; width: 488; height: 486
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var rail = root.dark ? "#6a6969" : "#ffffff"
            var inner = root.dark ? "#2d2b2b" : "#f5f5f5"
            var edge = root.dark ? "#232121" : "#d3d3d3"

            // Top recessed strip (y=1..9.5 inside y=17 -> global y=18..26.5)
            ctx.fillStyle = inner
            ctx.beginPath()
            ctx.roundedRect(1.0, 2.0, 486.0, 7.5, 4.0, 4.0)
            ctx.fill()
            var tg = ctx.createLinearGradient(0, 3.0, 0, 7.0)
            tg.addColorStop(0.0, edge)
            tg.addColorStop(0.4, root.dark ? "#2b2929" : "#ebebeb")
            tg.addColorStop(1.0, inner)
            ctx.fillStyle = tg
            ctx.fillRect(4.0, 3.0, 480.0, 4.0)
            ctx.fillStyle = rail
            ctx.fillRect(3.0, 1.0, 482.0, 2.0)
            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(4.0, 0.5, 480.0, 0.5)
            }

            // Bottom recessed strip (y=476.5..485 inside y=17 -> global y=493.5..502)
            ctx.fillStyle = inner
            ctx.beginPath()
            ctx.roundedRect(1.0, 476.5, 486.0, 7.5, 4.0, 4.0)
            ctx.fill()
            var bg = ctx.createLinearGradient(0, 483.0, 0, 479.0)
            bg.addColorStop(0.0, edge)
            bg.addColorStop(0.4, root.dark ? "#2b2929" : "#ebebeb")
            bg.addColorStop(1.0, inner)
            ctx.fillStyle = bg
            ctx.fillRect(4.0, 479.0, 480.0, 4.0)
            ctx.fillStyle = rail
            ctx.fillRect(3.0, 483.0, 482.0, 2.0)
            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(4.0, 485.0, 480.0, 0.5)
            }
        }
        Connections {
            target: root
            function onDarkChanged() { bezelFrame.requestPaint() }
        }
    }

    // Bottom grouped control card (x=20, y=508, w=482, h=87, r=10)
    Rectangle {
        x: 20; y: 508; width: 482; height: 87; radius: 10
        color: root.cardFill

        // Row 1: filename + R / H / W dimension readouts
        SmallField { x: 12; y: 14; width: 261; height: 24; value: root.filenameText }

        Text { x: 271; y: 20; text: "R"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.labelColor }
        SmallField { x: 284; y: 14; width: 49; height: 24; centered: true }

        Text { x: 335; y: 20; text: "H"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.labelColor }
        SmallField { x: 349; y: 14; width: 49; height: 24; centered: true }

        Text { x: 400; y: 20; text: "W"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.labelColor }
        SmallField { x: 416; y: 14; width: 49; height: 24; centered: true }

        // Row 2: rotate buttons + counter fields + Stop/Skip/Reject/Approve
        RotateEmblem {
            x: 15; y: 46; clockwise: false
            MouseArea { anchors.fill: parent; onClicked: root.rotateLeftClicked() }
        }
        RotateEmblem {
            x: 61; y: 46; clockwise: true
            MouseArea { anchors.fill: parent; onClicked: root.rotateRightClicked() }
        }

        SmallField { x: 100; y: 46; width: 42; height: 24; centered: true; value: root.currentIndexText }
        SmallField { x: 142; y: 46; width: 41; height: 24; centered: true; value: root.totalCountText }

        Repeater {
            model: [
                { label: "Stop",    x: 192, w: 61 },
                { label: "Skip",    x: 261, w: 61 },
                { label: "Reject",  x: 330, w: 61 },
                { label: "Approve", x: 399, w: 64 }
            ]
            Rectangle {
                x: modelData.x; y: 48; width: modelData.w; height: 20; radius: 5.5
                color: actMa.pressed ? root.cardBtnPressed : root.cardBtnFill
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.controlTextColor
                }
                MouseArea {
                    id: actMa
                    anchors.fill: parent
                    onClicked: {
                        if (index === 0) root.stopClicked()
                        else if (index === 1) root.skipClicked()
                        else if (index === 2) root.rejectClicked()
                        else root.approveClicked()
                    }
                }
            }
        }
    }
}
