// QuartzAppleRemotePane.qml — Quartz Composer Apple Remote inspector pane
// Nib: QuartzComposer.framework/QCAppleRemoteUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool exclusiveAccess: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 17; y: 18; width: 191; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.exclusiveAccess ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: excChk
                anchors.fill: parent
                visible: root.exclusiveAccess
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { excChk.requestPaint() }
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
            text: "Exclusive Access"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.exclusiveAccess = !root.exclusiveAccess
        }
    }

    Rectangle {
        x: 17; y: 42; width: 266; height: 73; radius: 10
        color: root.cardBg
        Text {
            x: 13; y: 11; width: 236
            text: "If enabled, this patch has exclusive access to Apple Remote services and prevents  other clients from accessing them."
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
