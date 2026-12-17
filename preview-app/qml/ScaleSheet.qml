import QtQuick
import QtQuick.Effects
import Ambrosia

// Exact Scale / Zoom percentage sheet, pixel-matched to macOS 26 Preview's
// PVScalePanel.nib (184×100 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    property string scaleText: ""
    property var onApply: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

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
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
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
            verticalAlignment: Text.AlignVCenter
        }

        // Scale field (frame 68, 20, 96×22 -> outer rim 67, 19, 98×24, r=6).
        Rectangle {
            x: 67
            y: 19
            width: 98
            height: 24
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: scaleInput.activeFocus ? "#017aff" : sheet.fieldRim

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
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel button (20, 56, 66×24 pt, radius 6).
        Rectangle {
            x: 20
            y: 56
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK primary button (98, 56, 66×24 pt, radius 6).
        Rectangle {
            x: 98
            y: 56
            width: 66
            height: 24
            radius: 6
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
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
