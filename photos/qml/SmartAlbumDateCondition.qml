import QtQuick
import Ambrosia

// Photos Smart Album Date condition row, pixel-matched to macOS 27.3
// Photos' IPXSmartAlbumConditionDateView.nib (412×28 pt).
Rectangle {
    id: root

    implicitWidth: 412
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string operatorLabel: ""
    property string startDate: "2/13/1982"
    property string endDate: "2/13/1982"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color dateInk: dark ? "#e2e2e2" : "#343434"
    readonly property color stepChevInk: dark ? "#b0b0b0" : "#898989"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#323131" : "#efefef"
    readonly property color stepRule: dark ? "#514f4f" : "#cbcbcb"

    component DateField: Item {
        property string value: ""
        width: 161; height: 22

        Rectangle {
            x: 0; y: 0; width: 141.5; height: 22; radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            Rectangle {
                visible: root.dark
                anchors.fill: parent
                anchors.margins: 1
                radius: 4
                color: "transparent"
                border.width: 2
                border.color: "#191919"
            }

            TextInput {
                x: 12; y: 0.5; width: parent.width - 18; height: 22
                text: parent.parent.value
                onTextChanged: parent.parent.value = text
                color: root.dateInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.features: ({ "tnum": 1 })
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
            }
        }

        Rectangle {
            x: 144; y: 1; width: 17; height: 20; radius: 5
            color: root.ctrlFill

            Rectangle { x: 2; y: 9.5; width: 13; height: 1; color: root.stepRule }

            Canvas {
                anchors.fill: parent
                property color ink: root.stepChevInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.35
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(5.2, 6.8); ctx.lineTo(8.5, 3.6); ctx.lineTo(11.8, 6.8)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(5.2, 13.2); ctx.lineTo(8.5, 16.4); ctx.lineTo(11.8, 13.2)
                    ctx.stroke()
                }
            }
        }
    }

    // Operator popup
    Rectangle {
        x: 2; y: 2; width: 57.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            visible: root.operatorLabel.length > 0
            x: 10; y: 0; width: parent.width - 26; height: 24
            text: root.operatorLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    DateField { x: 68.5; y: 4; value: root.startDate; onValueChanged: root.startDate = value }

    Text {
        x: 232.5; y: 7.5; width: 16.5; height: 16
        text: "to"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    DateField { x: 248.5; y: 4; value: root.endDate; onValueChanged: root.endDate = value }
}
