import QtQuick
import Ambrosia

// System Password Assistant pane, pixel-matched to macOS 26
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
    property var tips: ["Small System Font Text", "Small System Font Text", "Small System Font Text"]

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color comboGlyph: Theme.dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color trackEmpty: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackFill: Theme.dark ? "#515151" : "#bfbfbf"
    readonly property color tickInk: Theme.dark ? "#565656" : "#b6b6b6"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color tipsBg: Theme.dark ? "#565656" : "#ffffff"
    readonly property color tipsBorder: Theme.dark ? "#353535" : "#e5e5e5"

    // Type row
    Text {
        x: 10; y: 15; width: 64.5; height: 14
        text: "Type:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 80.5; y: 12; width: 255.5; height: 20; radius: 5; color: root.ctrlFill
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.passwordType; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        Canvas {
            x: parent.width - 17; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 4.5); ctx.lineTo(6, 2.0); ctx.lineTo(8.5, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 7.5); ctx.lineTo(6, 10.0); ctx.lineTo(8.5, 7.5); ctx.stroke()
            }
        }
    }

    // Suggestion row (NSComboBox outer border 79.5,39 257.5×22 radius 5)
    Text {
        x: 10; y: 43; width: 64.5; height: 14
        text: "Suggestion:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 79.5; y: 39; width: 257.5; height: 22; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 30; height: parent.height
            text: root.suggestion; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.suggestion = text
        }
        Rectangle {
            x: parent.width - 23; y: 3; width: 19; height: 16; radius: 4; color: root.comboBtnFill
            Canvas {
                anchors.centerIn: parent; width: 12; height: 12
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.comboGlyph; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(2.5, 4.2); ctx.lineTo(6, 7.8); ctx.lineTo(9.5, 4.2); ctx.stroke()
                }
            }
        }
    }

    // Length row (small ticked slider 80.5,72 233.5×18 + "12")
    Text {
        x: 10; y: 74; width: 64.5; height: 14
        text: "Length:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Item {
        x: 80.5; y: 72; width: 233.5; height: 18
        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: 44; height: 4; radius: 2; color: root.trackFill }
        Repeater {
            model: 24
            Rectangle {
                x: 4.5 + index * (223.5 / 23.0)
                y: 14.5; width: 1.5; height: 2.5; radius: 0.75; color: root.tickInk
            }
        }
        Rectangle {
            x: 39; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
    }
    Text {
        x: 320; y: 74.5; width: 18; height: 13
        text: String(root.passwordLength); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Quality row
    Text {
        x: 10; y: 102; width: 64.5; height: 14
        text: "Quality:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Separator (0,127.5 348×1)
    Rectangle { x: 0; y: 127.5; width: 348; height: 1; color: root.sepColor }

    // Tips section
    Text {
        x: 8; y: 137; width: 28; height: 13
        text: "Tips:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 10; y: 155; width: 326; height: 60
        color: root.tipsBg; border.width: 1; border.color: root.tipsBorder
        clip: true
        Column {
            x: 3; y: 2; spacing: 6
            Repeater {
                model: root.tips
                Text { text: modelData; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; height: 14; verticalAlignment: Text.AlignVCenter }
            }
        }
    }
}
