import QtQuick
import Ambrosia

// ColorSync Utility Print Dialog Extension accessory pane (FilterDocPDE, 386x228).
// Pixel-matched against macOS 27.3 ColorSync Utility.app (FilterDocPDE.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 386
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool autoRotate: true
    property bool scaleToFit: false
    property bool subRadiosEnabled: scaleToFit
    property string scaleText: ""
    property bool fillEntirePaper: true
    property int colorModeIndex: 1
    property bool colorTextDimmed: false
    property int intentIndex: 3
    property bool intentEnabled: true
    property bool blackPointCompensation: true
    property bool blackPointEnabled: true

    readonly property var colorModes: ["Prematch to printer profile", "Hand off to printer", "Print as color target"]
    readonly property var intents: ["Perceptual", "Relative Colorimetric", "Saturation", "Absolute Colorimetric"]

    signal helpClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkGlyph: dark ? "#e5e5e5" : "#262626"
    readonly property color disRadioFill: dark ? "#2e2d2d" : "#f5f5f5"
    readonly property color disCheckFill: dark ? "#302f2f" : "#f5f5f5"
    readonly property color disText: dark ? "#6d6d6d" : "#b8b8b8"
    readonly property color disPopupFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disPopupText: dark ? "#6d6d6d" : "#b8b8b8"
    readonly property color colorPopupText: colorTextDimmed ? disText : btnText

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

            Canvas {
                visible: root.autoRotate
                anchors.fill: parent
                property color ink: root.checkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height)
                    c.strokeStyle = ink; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.2); c.lineTo(12.2, 4.8); c.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Auto Rotate"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
        radius: 7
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            color: root.subRadiosEnabled ? (!root.fillEntirePaper ? root.checkActiveFill : root.checkFill) : root.disRadioFill

            Rectangle {
                visible: root.subRadiosEnabled && !root.fillEntirePaper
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.subRadiosEnabled ? root.btnText : root.disText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.subRadiosEnabled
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
            color: root.subRadiosEnabled ? (root.fillEntirePaper ? root.checkActiveFill : root.checkFill) : root.disRadioFill

            Rectangle {
                visible: root.subRadiosEnabled && root.fillEntirePaper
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.subRadiosEnabled ? root.btnText : root.disText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.subRadiosEnabled
            onClicked: root.fillEntirePaper = true
        }
    }

    // Color label + popup (17, 119 / 66.5, 115, 216x24)
    Text {
        x: 17
        y: 119.5
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 66.5
        y: 115
        width: 216
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.colorModes[root.colorModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.colorPopupText
        }

        // Dual up/down chevron at right edge
        Canvas {
            x: 197
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.colorModeIndex = (root.colorModeIndex + 1) % root.colorModes.length
        }
    }

    // Intent label + popup (66.5, 151 / 126.5, 147, 195x24)
    Text {
        x: 66.5
        y: 151.5
        text: "Intent:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 126.5
        y: 147
        width: 195
        height: 24
        radius: 7
        color: root.intentEnabled ? root.btnFill : root.disPopupFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.intents[root.intentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.intentEnabled ? root.btnText : root.disPopupText
        }

        Canvas {
            x: 176
            y: 5
            width: 14
            height: 14
            property color ink: root.intentEnabled ? root.btnText : root.disPopupText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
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

            Canvas {
                visible: root.blackPointEnabled && root.blackPointCompensation
                anchors.fill: parent
                property color ink: root.checkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height)
                    c.strokeStyle = ink; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.2); c.lineTo(12.2, 4.8); c.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use Black Point Compensation"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 14 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
