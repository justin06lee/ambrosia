// QuartzClearPane.qml — Quartz Composer Clear inspector pane
// Nib: QuartzComposer.framework/QCClearUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool clearColorBuffer: false
    property bool clearDepthBuffer: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    component WinCheck: Item {
        id: chk
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: chk.checked ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: chk.checked
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { tickCanvas.requestPaint() }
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
            text: chk.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: chk.toggled()
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    WinCheck {
        x: 17; y: 18; width: 184
        label: "Clear Color Buffer"
        checked: root.clearColorBuffer
        onToggled: root.clearColorBuffer = !root.clearColorBuffer
    }
    WinCheck {
        x: 17; y: 40; width: 184
        label: "Clear Depth Buffer"
        checked: root.clearDepthBuffer
        onToggled: root.clearDepthBuffer = !root.clearDepthBuffer
    }

    Rectangle {
        x: 17; y: 70; width: 266; height: 130; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 232
            text: "If the composition is drawing in the entire rendering destination, then clearing the color buffer is not needed.\n\nIf the composition does not render 3D objects, then clearing the depth buffer is not needed."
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
