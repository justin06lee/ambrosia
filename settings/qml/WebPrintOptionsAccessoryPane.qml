// WebPrintOptionsAccessoryPane.qml — macOS 27.3 Golden Gate Web printing backgrounds and headers accessory pane
// Nib: Safari.framework/PrintingAccessoryView (420x78)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 78
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool printBackgrounds: false
    property bool printHeadersFooters: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelText: dark ? "#dedddd" : "#272727"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 122.5; y: 20; width: 176; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.printBackgrounds ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: pbChk
                anchors.fill: parent
                visible: root.printBackgrounds
                onVisibleChanged: requestPaint()
                Connections { target: root; function onDarkChanged() { pbChk.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2); ctx.lineTo(6.7, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Print backgrounds"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.printBackgrounds = !root.printBackgrounds }
    }

    Item {
        x: 122.5; y: 42; width: 190; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.printHeadersFooters ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: phChk
                anchors.fill: parent
                visible: root.printHeadersFooters
                onVisibleChanged: requestPaint()
                Connections { target: root; function onDarkChanged() { phChk.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2); ctx.lineTo(6.7, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Print headers and footers"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.printHeadersFooters = !root.printHeadersFooters }
    }
}
