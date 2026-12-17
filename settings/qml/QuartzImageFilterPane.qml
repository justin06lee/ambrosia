// QuartzImageFilterPane.qml — Quartz Composer Core Image Filter inspector pane
// Nib: QuartzComposer.framework/QCImageFilterUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool normalizedCoordinates: false

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color cbOffBg: dark ? "#343434" : "#dedede"
    readonly property color cbOnBg: dark ? "#434343" : "#cdcdcd"
    readonly property color checkInk: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color labelText: dark ? "#dddddd" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 20; y: 22; width: 260; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.normalizedCoordinates ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: normChk
                anchors.fill: parent
                visible: root.normalizedCoordinates
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { normChk.requestPaint() }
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
            text: "Use Normalized Coordinates"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.normalizedCoordinates = !root.normalizedCoordinates
        }
    }

    Rectangle {
        x: 20; y: 48; width: 260; height: 200; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 232
            text: "If enabled, distance type parameters are normalized to the [0,2] range where 2.0 is the diagonal of the primary image, while position type parameters will be normalized to the [0,1] range where 1.0 is either the width or height of the primary image.\n\nNormalized coordinates work only with Core Image filters that have an input image and valid input parameters."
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
