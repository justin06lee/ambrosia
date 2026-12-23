// QuartzImageAccumulatorPane.qml — Quartz Composer Accumulator inspector pane
// Nib: QuartzComposer.framework/QCImageAccumulatorUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int formatIndex: 0
    property bool evaluateContinuously: false

    readonly property var formatItems: [
        "Default", "8 Bits Per Pixel", "16 Bits Per Pixel", "32 Bits Per Pixel"
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardSep: dark ? "#454343" : "#dedede"
    readonly property color cardPopupBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardCbOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCbOnBg: dark ? "#4a4848" : "#d3d3d3"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 28; y: 6
        text: "Accumulator Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 96; radius: 10
        color: root.cardBg

        Text {
            x: 15; y: 23
            text: "Format:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
        Item {
            x: 69; y: 21; width: 180; height: 20
            Rectangle { anchors.fill: parent; radius: 5; color: root.cardPopupBg }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.formatItems[root.formatIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            Canvas {
                id: fmtChev
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: root
                    function onDarkChanged() { fmtChev.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevronInk
                    ctx.lineWidth = 1.2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                    ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.formatIndex = (root.formatIndex + 1) % root.formatItems.length
            }
        }

        Rectangle { x: 12; y: 48.5; width: 238; height: 1; color: root.cardSep }

        Item {
            x: 13; y: 62; width: 235; height: 16
            Rectangle {
                x: 0; y: 1; width: 14; height: 14; radius: 4
                color: root.evaluateContinuously ? root.cardCbOnBg : root.cardCbOffBg
                Canvas {
                    id: evalChk
                    anchors.fill: parent
                    visible: root.evaluateContinuously
                    onVisibleChanged: requestPaint()
                    Connections {
                        target: root
                        function onDarkChanged() { evalChk.requestPaint() }
                    }
                    onPaint: {
                        const ctx = getContext("2d")
                        if (!ctx) return
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.checkInk
                        ctx.lineWidth = 1.65
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2)
                        ctx.lineTo(5.9, 9.9)
                        ctx.lineTo(10.6, 4.1)
                        ctx.stroke()
                    }
                }
            }
            Text {
                x: 18; y: 1
                text: "Evaluate Continuously"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.evaluateContinuously = !root.evaluateContinuously
            }
        }
    }
}
