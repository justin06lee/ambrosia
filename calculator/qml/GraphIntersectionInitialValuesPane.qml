import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Find Intersection -> 3-variable Initial Values card
// (IntersectionFinder.nib, 300x185).
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 185

    property bool dark: Theme.dark
    property string xValue: ""
    property string yValue: ""
    property string zValue: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color stepBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color stepSeam: dark ? "#575555" : "#c4c4c4"
    readonly property color stepInk: dark ? "#b0afaf" : "#5b5b5b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 29; y: 10; width: 100; height: 16
        text: "Initial Values:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 24; width: 260; height: 141; radius: 12
        color: root.cardBg
    }

    component InputRow: Item {
        property string value: ""
        signal edited(string t)
        x: 0; width: 300; height: 26

        Text {
            x: 118; y: 5; width: 12.5; height: 16
            text: "="
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 133.5; y: 0; width: 107.5; height: 26; radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: parent.parent.value
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                onTextEdited: parent.parent.edited(text)
            }
        }

        Rectangle {
            x: 246; y: 1.5; width: 20; height: 23; radius: 6
            color: root.stepBg
            Rectangle { x: 2.5; y: 11; width: 15; height: 1; color: root.stepSeam }
            Canvas {
                anchors.fill: parent
                property color ink: root.stepInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(6.2, 8.0); ctx.lineTo(10.0, 4.2); ctx.lineTo(13.8, 8.0)
                    ctx.moveTo(6.2, 15.0); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.0)
                    ctx.stroke()
                }
            }
        }
    }

    InputRow { y: 40.5; value: root.xValue; onEdited: (t) => root.xValue = t }
    InputRow { y: 81.5; value: root.yValue; onEdited: (t) => root.yValue = t }
    InputRow { y: 122.5; value: root.zValue; onEdited: (t) => root.zValue = t }
}
