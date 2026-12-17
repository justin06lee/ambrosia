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

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color cardSep: dark ? "#404040" : "#d6d6d6"
    readonly property color cardPopupBg: dark ? "#363636" : "#dcdcdc"
    readonly property color cardCbOffBg: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color cardCbOnBg: dark ? "#434343" : "#cdcdcd"
    readonly property color checkInk: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color labelText: dark ? "#dddddd" : "#262626"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#262626"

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
