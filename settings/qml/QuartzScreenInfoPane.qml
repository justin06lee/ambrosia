// QuartzScreenInfoPane.qml — Quartz Composer Screen Info inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCScreenInfoUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool useFullDestination: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color cbLabelText: dark ? "#e0e0e0" : "#242424"
    readonly property color noteText: dark ? "#fbfbfb" : "#050505"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Top checkbox: Use Full Rendering Destination (17, 18, 265x16)
    Item {
        x: 17; y: 18; width: 265; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.useFullDestination ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: root.useFullDestination
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { chkCanvas.requestPaint() }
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
            text: "Use Full Rendering Destination"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.cbLabelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useFullDestination = !root.useFullDestination
        }
    }

    // Description card (17, 48, 266x149)
    Rectangle {
        x: 17; y: 48; width: 266; height: 149; radius: 10
        color: root.cardBg

        Text {
            x: 12; y: 17; width: 238
            text: "If this setting is enabled, Rendering Destination Dimensions will return the dimensions of the \"full\" rendering area instead of the default \"clean\" rendering area.\n\nNote that this setting is effective only on Mac OS X 10.4.4 and later."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.noteText
        }
    }
}
