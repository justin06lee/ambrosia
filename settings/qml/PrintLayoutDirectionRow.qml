// macOS 27.3 Print Dialog Layout Direction row — pixel-matched to PMLayout-view-478x30-5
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
    // 0 = Z (L->R, T->B), 1 = S (R->L, T->B), 2 = N-right (T->B, L->R), 3 = N-left (T->B, R->L)
    property int directionIndex: 0

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color capsuleFill: dark ? "#353333" : "#ebebeb"
    readonly property color selFill: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color divColor: dark ? "#646363" : "#b4b4b4"
    readonly property color gridStroke: dark ? "#686767" : "#b4b4b4"
    readonly property color gridSelStroke: dark ? "#7a7979" : "#9e9e9e"
    readonly property color arrowColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 140
        height: 16
        text: "Layout Direction"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // 4-segment pill control (386,1 80x28, r: 14)
    Rectangle {
        x: 386
        y: 1
        width: 80
        height: 28
        radius: 14
        color: root.capsuleFill

        // Selected segment highlight capsule
        Rectangle {
            x: root.directionIndex * 19.7
            y: 0
            width: 21
            height: 28
            radius: 10.5
            color: root.selFill
        }

        // Dividers between unselected segments
        Repeater {
            model: 3
            Rectangle {
                required property int index
                visible: root.directionIndex !== index && root.directionIndex !== index + 1
                x: (index + 1) * 20
                y: 5.5
                width: 1
                height: 17
                color: root.divColor
            }
        }

        Canvas {
            id: dirIcons
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)

                function drawGrid(ox, sel) {
                    ctx.strokeStyle = sel ? root.gridSelStroke : root.gridStroke
                    ctx.lineWidth = 1.2
                    var xs = [ox + 2.5, ox + 10.5]
                    var ys = [6.5, 14.5]
                    for (var i = 0; i < 2; ++i) {
                        for (var j = 0; j < 2; ++j) {
                            ctx.beginPath()
                            ctx.roundedRect(xs[i], ys[j], 6.5, 6.5, 1.5, 1.5)
                            ctx.stroke()
                        }
                    }
                }

                for (var s = 0; s < 4; ++s) {
                    var ox = s * 20
                    drawGrid(ox, root.directionIndex === s)

                    ctx.strokeStyle = root.arrowColor
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    if (s === 0) {
                        // Z: top-left -> top-right -> bot-left -> bot-right + right arrowhead
                        ctx.moveTo(ox + 5.5, 9.8)
                        ctx.lineTo(ox + 13.8, 9.8)
                        ctx.lineTo(ox + 5.5, 18.0)
                        ctx.lineTo(ox + 14.2, 18.0)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(ox + 12.2, 16.0)
                        ctx.lineTo(ox + 14.5, 18.0)
                        ctx.lineTo(ox + 12.2, 20.0)
                        ctx.stroke()
                    } else if (s === 1) {
                        // S: top-right -> top-left -> bot-right -> bot-left + left arrowhead
                        ctx.moveTo(ox + 14.2, 9.8)
                        ctx.lineTo(ox + 5.8, 9.8)
                        ctx.lineTo(ox + 14.2, 18.0)
                        ctx.lineTo(ox + 5.5, 18.0)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(ox + 7.5, 16.0)
                        ctx.lineTo(ox + 5.2, 18.0)
                        ctx.lineTo(ox + 7.5, 20.0)
                        ctx.stroke()
                    } else if (s === 2) {
                        // Top-left -> bot-left -> top-right -> bot-right + down arrowhead
                        ctx.moveTo(ox + 5.8, 9.5)
                        ctx.lineTo(ox + 5.8, 18.2)
                        ctx.lineTo(ox + 13.8, 9.5)
                        ctx.lineTo(ox + 13.8, 18.4)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(ox + 11.8, 16.5)
                        ctx.lineTo(ox + 13.8, 18.8)
                        ctx.lineTo(ox + 15.8, 16.5)
                        ctx.stroke()
                    } else {
                        // Top-right -> bot-right -> top-left -> bot-left + down arrowhead
                        ctx.moveTo(ox + 13.8, 9.5)
                        ctx.lineTo(ox + 13.8, 18.2)
                        ctx.lineTo(ox + 5.8, 9.5)
                        ctx.lineTo(ox + 5.8, 18.4)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(ox + 3.8, 16.5)
                        ctx.lineTo(ox + 5.8, 18.8)
                        ctx.lineTo(ox + 7.8, 16.5)
                        ctx.stroke()
                    }
                }
            }
            Connections {
                target: root
                function onDarkChanged() { dirIcons.requestPaint() }
                function onDirectionIndexChanged() { dirIcons.requestPaint() }
            }
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 4
                MouseArea {
                    required property int index
                    width: 20
                    height: 28
                    onClicked: root.directionIndex = index
                }
            }
        }
    }
}
