import QtQuick
import Ambrosia

// ColorSync Print Dialog Extension (PDE), pixel-matched to macOS 27.3
// ColorSync Utility FilterDocPDE.nib (386×228 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 386
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool autoRotate: true
    property bool scaleToFit: false
    property bool subRadiosEnabled: scaleToFit
    property bool fillPaper: true
    property string scaleText: ""
    onScaleTextChanged: if (scaleInput.text !== scaleText) scaleInput.text = scaleText
    property string colorMode: "Hand off to printer"
    property string intent: "Absolute Colorimetric"
    property bool intentEnabled: true
    property bool blackPointComp: true

    signal helpClicked()

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#b8b8b8"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color disCtrlBg: dark ? "#2e2d2d" : "#f5f5f5"
    readonly property color disChkBg: dark ? "#302f2f" : "#f5f5f5"
    readonly property color dotInk: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    // Auto Rotate checkbox (15,7)
    Rectangle {
        x: 15; y: 7; width: 16; height: 16; radius: 4.5
        color: root.autoRotate ? root.radOnBg : root.ctrlBg
        Canvas {
            visible: root.autoRotate; anchors.fill: parent
            property color ink: root.dotInk; onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height)
                c.strokeStyle = ink; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.2); c.lineTo(12.2, 4.8); c.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.autoRotate = !root.autoRotate }
    }
    Text { x: 37; y: 7.5; height: 16; text: "Auto Rotate"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Scale radio (13,40)
    Rectangle {
        x: 13; y: 40; width: 16; height: 16; radius: 8
        color: !root.scaleToFit ? root.radOnBg : root.ctrlBg
        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.dotInk; visible: !root.scaleToFit }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.scaleToFit = false }
    }
    Text { x: 35; y: 40.5; height: 16; text: "Scale:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Scale field (110,36 71×26 outer)
    Rectangle {
        x: 110; y: 36; width: 71; height: 26; radius: 7
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: scaleInput
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.scaleText; onTextChanged: root.scaleText = text
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Scale to Fit radio (13,62)
    Rectangle {
        x: 13; y: 62; width: 16; height: 16; radius: 8
        color: root.scaleToFit ? root.radOnBg : root.ctrlBg
        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.dotInk; visible: root.scaleToFit }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.scaleToFit = true }
    }
    Text { x: 35; y: 62.5; height: 16; text: "Scale to Fit:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Sub-radios (111,66 and 111,84)
    Rectangle {
        x: 111; y: 66; width: 16; height: 16; radius: 8
        color: root.subRadiosEnabled ? (!root.fillPaper ? root.radOnBg : root.ctrlBg) : root.disCtrlBg
        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.dotInk; visible: root.subRadiosEnabled && !root.fillPaper }
        MouseArea { anchors.fill: parent; enabled: root.subRadiosEnabled; onClicked: root.fillPaper = false }
    }
    Text { x: 133; y: 66; height: 16; text: "Print Entire Image"; color: root.subRadiosEnabled ? root.labelInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Rectangle {
        x: 111; y: 84; width: 16; height: 16; radius: 8
        color: root.subRadiosEnabled ? (root.fillPaper ? root.radOnBg : root.ctrlBg) : root.disCtrlBg
        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.dotInk; visible: root.subRadiosEnabled && root.fillPaper }
        MouseArea { anchors.fill: parent; enabled: root.subRadiosEnabled; onClicked: root.fillPaper = true }
    }
    Text { x: 133; y: 84; height: 16; text: "Fill Entire Paper"; color: root.subRadiosEnabled ? root.labelInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Color row (15,119 & popup 66.5,115 216×24)
    Text { x: 17; y: 119.5; width: 38.5; height: 16; text: "Color:"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 66.5; y: 115; width: 216; height: 24; radius: 7
        color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: root.colorMode; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: 196; y: 6; width: 12; height: 12
            property color ink: root.labelInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Intent row (64.5,151 & popup 126.5,147 195×24)
    Text { x: 66.5; y: 151.5; width: 41; height: 16; text: "Intent:"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 126.5; y: 147; width: 195; height: 24; radius: 7
        color: root.intentEnabled ? root.popFill : root.popDisFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: root.intent; color: root.intentEnabled ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: 175; y: 6; width: 12; height: 12
            property color ink: root.intentEnabled ? root.labelInk : root.disabledInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Use Black Point Compensation checkbox (66.5,175)
    Rectangle {
        x: 66.5; y: 175; width: 16; height: 16; radius: 4.5
        color: root.intentEnabled ? (root.blackPointComp ? root.radOnBg : root.ctrlBg) : root.disChkBg
        Canvas {
            visible: root.intentEnabled && root.blackPointComp; anchors.fill: parent
            property color ink: root.dotInk; onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height)
                c.strokeStyle = ink; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.2); c.lineTo(12.2, 4.8); c.stroke()
            }
        }
        MouseArea { anchors.fill: parent; enabled: root.intentEnabled; onClicked: root.blackPointComp = !root.blackPointComp }
    }
    Text { x: 88.5; y: 175; height: 16; text: "Use Black Point Compensation"; color: root.intentEnabled ? root.labelInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Help circle button (356,198 24×24)
    Rectangle {
        x: 356; y: 198; width: 24; height: 24; radius: 12; color: root.popFill
        Text { anchors.centerIn: parent; text: "?"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 14 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
