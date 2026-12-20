// QuartzMeshRendererPane.qml — Quartz Composer Mesh Renderer inspector pane
// Nib: QuartzComposer.framework/QCMeshRendererUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool wireframeMode: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color cbOffBg: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOnBg: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color labelBold: dark ? "#e5e5e5" : "#262626"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 18; y: 19; width: 109; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.wireframeMode ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: wfChk
                anchors.fill: parent
                visible: root.wireframeMode
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { wfChk.requestPaint() }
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
            text: "Wireframe Mode"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.wireframeMode = !root.wireframeMode
        }
    }

    Rectangle {
        x: 18; y: 40; width: 266; height: 57; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 12; width: 238
            text: "Use the wireframe mode to visualize how the mesh is drawn."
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
