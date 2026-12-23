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
    property bool hasBypass: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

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

    Item {
        x: 20; y: 258; width: 260; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.hasBypass ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: bypassChk
                anchors.fill: parent
                visible: root.hasBypass
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { bypassChk.requestPaint() }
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
            text: "Has Bypass"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.hasBypass = !root.hasBypass
        }
    }

    Rectangle {
        x: 20; y: 284; width: 260; height: 80; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 232
            text: "If enabled, a new boolean input will be present allowing to bypass the filter processing."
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
