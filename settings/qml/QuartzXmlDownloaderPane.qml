// QuartzXmlDownloaderPane.qml — Quartz Composer XML Downloader inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCXMLDownloaderUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool synchronousDownload: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color cardCbOffBg: dark ? "#484747" : "#e5e5e5"
    readonly property color cardCbOnBg: dark ? "#525151" : "#dddddd"
    readonly property color checkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color labelBold: dark ? "#e5e5e5" : "#262626"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 28; y: 6
        text: "Download Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 46; radius: 10
        color: root.cardBg

        Item {
            x: 17; y: 10; width: 209; height: 16
            Rectangle {
                x: 0; y: 1; width: 14; height: 14; radius: 4
                color: root.synchronousDownload ? root.cardCbOnBg : root.cardCbOffBg
                Canvas {
                    id: xmlChk
                    anchors.fill: parent
                    visible: root.synchronousDownload
                    onVisibleChanged: requestPaint()
                    Connections {
                        target: root
                        function onDarkChanged() { xmlChk.requestPaint() }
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
                text: "Synchronous Download"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.synchronousDownload = !root.synchronousDownload
            }
        }
    }
}
