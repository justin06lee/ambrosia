import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Evaluator -> Display Vector card
// (Evaluator.nib, 300x86).
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 86

    property bool dark: Theme.dark
    property bool showVector: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color ctrlOn: dark ? "#484646" : "#d5d5d5"
    readonly property color ctrlMark: dark ? "#e3e3e3" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 29; y: 10; width: 65; height: 16
        text: "Display"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 24; width: 260; height: 42; radius: 12
        color: root.cardBg
    }

    Item {
        x: 34; y: 37; width: 80; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showVector ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: root.showVector
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.7, 11.2)
                    ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Vector"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.showVector = !root.showVector
        }
    }
}
