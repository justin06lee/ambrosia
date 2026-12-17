import QtQuick
import Ambrosia

// Shared macOS Password Assistant panel, pixel-matched to macOS 26
// SecurityInterface.framework SFPasswordAsstView.nib (348×227 pt).
Rectangle {
    id: root

    implicitWidth: 348
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string passwordType: "Manual"
    property string suggestion: ""
    property int passwordLength: 12
    property int minLength: 8
    property int maxLength: 31
    property var tips: [
        "Small System Font Text",
        "Small System Font Text",
        "Small System Font Text"
    ]

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color trackFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackActive: Theme.dark ? "#515151" : "#bfbfbf"
    readonly property color tickColor: Theme.dark ? "#5a5a5a" : "#c0c0c0"
    readonly property color dividerColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color tipsBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color tipsFill: Theme.dark ? "#565656" : "#ffffff"

    Text { x: 10; y: 15; width: 64.5; height: 14; text: "Type:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 80.5; y: 12; width: 255.5; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: root.passwordType
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 3.5; width: 10; height: 13
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.8); ctx.lineTo(5.0, 2.2); ctx.lineTo(7.5, 4.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 8.2); ctx.lineTo(5.0, 10.8); ctx.lineTo(7.5, 8.2)
                ctx.stroke()
            }
        }
    }

    Text { x: 10; y: 43; width: 64.5; height: 14; text: "Suggestion:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 79.5; y: 39; width: 257.5; height: 22; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 7; y: 0; width: parent.width - 30; height: 22
            text: root.suggestion
            onTextChanged: root.suggestion = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
        }
        Rectangle {
            x: parent.width - 23; y: 4; width: 19; height: 14; radius: 3.5
            color: root.comboBtnFill
            Canvas {
                anchors.centerIn: parent
                width: 9; height: 9
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.35
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(1.8, 3.2); ctx.lineTo(4.5, 5.9); ctx.lineTo(7.2, 3.2)
                    ctx.stroke()
                }
            }
        }
    }

    Text { x: 10; y: 74; width: 64.5; height: 14; text: "Length:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Item {
        id: slider
        x: 80.5; y: 72; width: 233.5; height: 18
        readonly property real frac: (root.passwordLength - root.minLength) / Math.max(1, root.maxLength - root.minLength)

        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.trackFill
            Rectangle {
                x: 0; y: 0; width: Math.max(4, Math.min(parent.width, slider.frac * (slider.width - 10) + 5)); height: 4; radius: 2
                color: root.trackActive
            }
        }

        Repeater {
            model: 24
            Rectangle {
                x: 4 + index * ((slider.width - 10) / 23)
                y: 14
                width: 2; height: 2; radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: slider.frac * (slider.width - 10)
            y: 0; width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5
            border.color: "#cccccc"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 5) / (slider.width - 10)))
                root.passwordLength = Math.round(root.minLength + f * (root.maxLength - root.minLength))
            }
            onPressed: function(m) { updateFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) updateFromX(m.x) }
        }
    }

    Text {
        x: 320; y: 74.5; width: 16; height: 13
        text: String(root.passwordLength)
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 10
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text { x: 10; y: 102; width: 64.5; height: 14; text: "Quality:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 0; y: 127.5; width: 348; height: 1; color: root.dividerColor }

    Text { x: 8; y: 137; width: 26; height: 13; text: "Tips:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 10; y: 155; width: 326; height: 60
        color: root.tipsFill
        border.width: 1
        border.color: root.tipsBorder
        clip: true

        Column {
            x: 3; y: 2; width: parent.width - 6; spacing: 6
            Repeater {
                model: root.tips
                Text {
                    width: parent.width; height: 15
                    text: modelData
                    color: root.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }
}
