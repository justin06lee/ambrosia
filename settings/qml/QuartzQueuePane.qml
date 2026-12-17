// QuartzQueuePane.qml — Quartz Composer Queue inspector pane
// Nib: QuartzComposer.framework/QCQueueUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool evaluateContinuously: false

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color cbOffBg: dark ? "#343434" : "#dedede"
    readonly property color cbOnBg: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkInk: dark ? "#e1e1e1" : "#202020"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color labelText: dark ? "#dddddd" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 17; y: 18; width: 235; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.evaluateContinuously ? root.cbOnBg : root.cbOffBg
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

    Rectangle {
        x: 17; y: 38; width: 266; height: 78; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 232
            text: "If enabled, the incoming value will be queued continuously, instead of only when changing."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }
}
