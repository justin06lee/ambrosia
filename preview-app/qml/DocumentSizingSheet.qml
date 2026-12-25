import QtQuick
import Ambrosia

// Preview Tools ▸ Adjust Size… modal sheet, pixel-matched to macOS 27.3
// Preview.app PVDocumentSizing.nib (415×409 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 415
    implicitHeight: 409
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string fitPreset: "Item1"
    property string fitUnit: "pixels"
    property string widthValue: ""
    onWidthValueChanged: if (widthField.text !== widthValue) widthField.text = widthValue
    property string heightValue: ""
    onHeightValueChanged: if (heightField.text !== heightValue) heightField.text = heightValue
    property string resolutionValue: ""
    onResolutionValueChanged: if (resField.text !== resolutionValue) resField.text = resolutionValue
    property string sizeUnit: "Item1"
    property string resolutionUnit: "Item1"
    property bool scaleProportionally: false
    property bool resampleImage: false
    property string resultingLine1: "System Font Text"
    property string resultingLine2: "System Font Text"

    signal fitPresetClicked()
    signal sizeUnitClicked()
    signal resolutionUnitClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardCtrlFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardCtrlPressed: dark ? "#484646" : "#d5d5d5"
    readonly property color winBtnFill: dark ? "#353333" : "#ebebeb"
    readonly property color winBtnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color lockInk: dark ? "#9a9999" : "#6a6a6a"

    component CardPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: ma.pressed ? root.cardCtrlPressed : root.cardCtrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: parent.label; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: parent.width - 20; y: 5; width: 14; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component CardField: Rectangle {
        property alias text: inp.text
        width: 106; height: 26; radius: 7
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: inp
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    component CardCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: parent.parent.checked
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: parent.label; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    // 1. Image Dimensions box (20,32 375×233)
    Text { x: 31; y: 20; height: 14; text: "Image Dimensions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Rectangle {
        x: 20; y: 32; width: 375; height: 233; radius: 10; color: root.boxBg

        // Fit into row
        Text { x: 33.5; y: 24; width: 47.5; height: 16; horizontalAlignment: Text.AlignRight; text: "Fit into:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        CardPopup { x: 89; y: 20; width: 124; label: root.fitPreset; onClicked: root.fitPresetClicked() }
        Text { x: 221; y: 24; width: 39; height: 16; text: root.fitUnit; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

        // Width / Height / Resolution fields
        Text { x: 39; y: 68; width: 42; height: 16; horizontalAlignment: Text.AlignRight; text: "Width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        CardField { id: widthField; x: 88; y: 63; text: root.widthValue; onTextChanged: root.widthValue = text }

        Text { x: 35; y: 102; width: 46; height: 16; horizontalAlignment: Text.AlignRight; text: "Height:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        CardField { id: heightField; x: 88; y: 97; text: root.heightValue; onTextChanged: root.heightValue = text }

        // Open/closed padlock icon between Width/Height & unit popup (210.5,85 17×15)
        Canvas {
            x: 210.5; y: 85; width: 17; height: 15
            property color ink: root.lockInk
            property bool locked: root.scaleProportionally
            onInkChanged: requestPaint()
            onLockedChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.1; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.strokeRect(2.0, 7.0, 8.0, 6.0)
                ctx.beginPath()
                if (locked) {
                    ctx.arc(6.0, 6.5, 2.8, Math.PI, 0, false)
                    ctx.lineTo(8.8, 7.0)
                } else {
                    ctx.moveTo(9.0, 7.0); ctx.lineTo(9.0, 4.5)
                    ctx.arc(11.6, 4.5, 2.6, Math.PI, 0, false)
                    ctx.lineTo(14.2, 6.2)
                }
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.scaleProportionally = !root.scaleProportionally }
        }
        CardPopup { x: 235; y: 81; width: 124; label: root.sizeUnit; onClicked: root.sizeUnitClicked() }

        Text { x: 11.5; y: 136; width: 69.5; height: 16; horizontalAlignment: Text.AlignRight; text: "Resolution:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        CardField { id: resField; x: 88; y: 131; text: root.resolutionValue; onTextChanged: root.resolutionValue = text }
        CardPopup { x: 235; y: 132; width: 124; label: root.resolutionUnit; onClicked: root.resolutionUnitClicked() }

        // Checkboxes
        CardCheck { x: 89; y: 169.5; width: 145; checked: root.scaleProportionally; label: "Scale proportionally"; onToggled: root.scaleProportionally = !root.scaleProportionally }
        CardCheck { x: 89; y: 197; width: 130; checked: root.resampleImage; label: "Resample image"; onToggled: root.resampleImage = !root.resampleImage }
    }

    // 2. Resulting Size box (20,285 375×60)
    Text { x: 31; y: 273; height: 14; text: "Resulting Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Rectangle {
        x: 20; y: 285; width: 375; height: 60; radius: 10; color: root.boxBg

        Text { x: 16; y: 10; width: 345; height: 16; text: root.resultingLine1; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Text { x: 16; y: 34; width: 345; height: 16; text: root.resultingLine2; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }

    // 3. Cancel & OK buttons (251,365 & 329,365, 66×24, r=7)
    Rectangle {
        x: 251; y: 365; width: 66; height: 24; radius: 7
        color: canMa.pressed ? root.winBtnPressed : root.winBtnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 329; y: 365; width: 66; height: 24; radius: 7
        color: okMa.pressed ? root.winBtnPressed : root.winBtnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
