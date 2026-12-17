import QtQuick
import Ambrosia

// Photos Smart Album ComboBox Range condition row, pixel-matched to macOS 26
// Photos' IPXSmartAlbumConditionComboBoxView.nib (421×28 pt).
Rectangle {
    id: root

    implicitWidth: 421
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string operatorLabel: ""
    property string minValue: ""
    property string maxValue: ""

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color comboChevron: Theme.dark ? "#e2e2e2" : "#1f1f1f"

    component ComboField: Rectangle {
        property string value: ""
        width: 101; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 34; height: 26
            text: parent.value
            onTextChanged: parent.value = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }

        Rectangle {
            x: parent.width - 28; y: 4; width: 22.5; height: 18; radius: 5
            color: root.comboBtnFill

            Canvas {
                anchors.fill: parent
                property color ink: root.comboChevron
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(7.5, 7.2); ctx.lineTo(11.2, 11.0); ctx.lineTo(14.9, 7.2)
                    ctx.stroke()
                }
            }
        }
    }

    Rectangle {
        x: 2; y: 2; width: 192.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            visible: root.operatorLabel.length > 0
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.operatorLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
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

    ComboField { x: 203.5; y: 1; value: root.minValue; onValueChanged: root.minValue = value }

    Text {
        x: 303.5; y: 6; width: 16.5; height: 16
        text: "to"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    ComboField { x: 319; y: 1; value: root.maxValue; onValueChanged: root.maxValue = value }
}
