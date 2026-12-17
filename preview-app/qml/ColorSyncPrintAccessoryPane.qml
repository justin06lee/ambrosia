import QtQuick
import Ambrosia

// ColorSync Utility Print Dialog Extension accessory pane (FilterDocPDE, 386x228).
// Pixel-matched against macOS 26 ColorSync Utility.app (FilterDocPDE.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 386
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool autoRotate: false
    property bool scaleToFit: false
    property string scaleText: ""
    property bool fillEntirePaper: false
    property int colorModeIndex: 0
    property int intentIndex: 0
    property bool intentEnabled: false
    property bool blackPointCompensation: false
    property bool blackPointEnabled: false

    readonly property var colorModes: ["Prematch to printer profile", "Hand off to printer", "Print as color target"]
    readonly property var intents: ["Perceptual", "Relative Colorimetric", "Saturation", "Absolute Colorimetric"]

    signal helpClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color disRadioFill: dark ? "#292929" : "#eaeaea"
    readonly property color disCheckFill: dark ? "#292929" : "#e9e9e9"
    readonly property color disText: dark ? "#565656" : "#b6b6b6"
    readonly property color disPopupFill: dark ? "#262626" : "#ececec"
    readonly property color disPopupText: dark ? "#5c5c5c" : "#afafaf"
    readonly property color colorPopupText: dark ? "#636363" : "#a8a8a8"

    // Auto Rotate checkbox (15, 7, 16x16)
    Item {
        x: 15
        y: 7
        width: 110
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.autoRotate ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.autoRotate
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Auto Rotate"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.autoRotate = !root.autoRotate
        }
    }

    // Scale radio (13, 40)
    Item {
        x: 13
        y: 40
        width: 85
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: !root.scaleToFit ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: !root.scaleToFit
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Scale:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.scaleToFit = false
        }
    }

    // Scale text field (110, 36, 71x26)
    Rectangle {
        x: 110
        y: 36
        width: 71
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleText
            onTextEdited: root.scaleText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Scale to Fit radio (13, 62)
    Item {
        x: 13
        y: 62
        width: 96
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.scaleToFit ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: root.scaleToFit
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Scale to Fit:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.scaleToFit = true
        }
    }

    // Print Entire Image sub-radio (111, 66)
    Item {
        x: 111
        y: 66
        width: 135
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.scaleToFit ? (!root.fillEntirePaper ? root.checkActiveFill : root.checkFill) : root.disRadioFill

            Rectangle {
                visible: root.scaleToFit && !root.fillEntirePaper
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Print Entire Image"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.scaleToFit ? root.btnText : root.disText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.scaleToFit
            onClicked: root.fillEntirePaper = false
        }
    }

    // Fill Entire Paper sub-radio (111, 84)
    Item {
        x: 111
        y: 84
        width: 135
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.scaleToFit ? (root.fillEntirePaper ? root.checkActiveFill : root.checkFill) : root.disRadioFill

            Rectangle {
                visible: root.scaleToFit && root.fillEntirePaper
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Fill Entire Paper"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.scaleToFit ? root.btnText : root.disText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.scaleToFit
            onClicked: root.fillEntirePaper = true
        }
    }

    // Color label + popup (15, 119 / 66.5, 115, 216x24)
    Text {
        x: 15
        y: 119
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 66.5
        y: 115
        width: 216
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.colorModes[root.colorModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.colorPopupText
        }

        // Dual up/down chevron at right edge
        Canvas {
            x: 197
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.colorModeIndex = (root.colorModeIndex + 1) % root.colorModes.length
        }
    }

    // Intent label + popup (64.5, 151 / 126.5, 147, 195x24)
    Text {
        x: 64.5
        y: 151
        text: "Intent:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 126.5
        y: 147
        width: 195
        height: 24
        radius: 6
        color: root.intentEnabled ? root.btnFill : root.disPopupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.intents[root.intentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.intentEnabled ? root.btnText : root.disPopupText
        }

        Canvas {
            x: 176
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.intentEnabled ? root.btnText : root.disPopupText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
                function onIntentEnabledChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.intentEnabled
            onClicked: root.intentIndex = (root.intentIndex + 1) % root.intents.length
        }
    }

    // Use Black Point Compensation checkbox (66.5, 175)
    Item {
        x: 66.5
        y: 175
        width: 220
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.blackPointEnabled ? (root.blackPointCompensation ? root.checkActiveFill : root.checkFill) : root.disCheckFill

            Text {
                visible: root.blackPointEnabled && root.blackPointCompensation
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use Black Point Compensation"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.blackPointEnabled ? root.btnText : root.disText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.blackPointEnabled
            onClicked: root.blackPointCompensation = !root.blackPointCompensation
        }
    }

    // Help (?) circular button (356, 198, 24x24)
    Rectangle {
        x: 356
        y: 198
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
