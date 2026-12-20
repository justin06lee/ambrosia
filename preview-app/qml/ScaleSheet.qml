import QtQuick
import QtQuick.Effects
import Ambrosia

// Exact Scale / Zoom percentage sheet, pixel-matched to macOS 27.3 Preview's
// PVScalePanel.nib (184×100 pt, true sRGB).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property real cardRadius: 22
    property alias cardItem: card

    property string scaleText: ""
    property var onApply: null

    readonly property color ground: Theme.dark ? "#312d2b" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#44403d" : "#efefef")
        : (Theme.dark ? "#464240" : "#efefef")
    readonly property color ctrlPressed: Theme.dark ? "#544f4c" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#4a4644" : "#e0e0e0"
    readonly property color focusRing: Theme.dark ? "#2c6f9d" : "#97b7fb"
    readonly property color primaryFill: activeControls ? "#007aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color btnInk: Theme.dark ? "#e6e6e5" : "#303030"

    function open(currentPercent, cb) {
        scaleText = currentPercent ? String(Math.round(currentPercent)) : "100";
        onApply = cb || null;
        visible = true;
        scaleInput.forceActiveFocus();
        scaleInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onApply = null;
    }

    function submit() {
        const val = parseFloat(scaleText.replace("%", "").trim());
        const cb = onApply;
        visible = false;
        onApply = null;
        if (cb && isFinite(val) && val > 0) cb(val);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 184
        height: 100
        radius: sheet.cardRadius
        color: sheet.ground
        border.width: sheet.cardRadius > 0 ? 1 : 0
        border.color: Theme.dark ? "#464240" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Scale: label (28, 24, 34×14 pt, 11pt Regular).
        Text {
            x: 28
            y: 24
            width: 34
            height: 14
            text: "Scale:"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: sheet.labelInk
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Scale field (67, 19, 98×24, r=7, continuous 3 pt focus ring).
        Rectangle {
            x: 67
            y: 19
            width: 98
            height: 24
            radius: 7
            color: sheet.fieldFill
            border.width: scaleInput.activeFocus ? 0 : 1
            border.color: sheet.fieldRim

            Rectangle {
                visible: scaleInput.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 10
                color: "transparent"
                border.width: 3
                border.color: sheet.focusRing
            }

            TextInput {
                id: scaleInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.scaleText
                onTextEdited: sheet.scaleText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: sheet.labelInk
                selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                selectedTextColor: sheet.labelInk
                renderType: Text.NativeRendering
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel button (20, 56, 66×24 pt, radius 7).
        Rectangle {
            x: 20
            y: 56
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK primary button (98, 56, 66×24 pt, radius 7).
        Rectangle {
            x: 98
            y: 56
            width: 66
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
}
