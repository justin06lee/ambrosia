import QtQuick
import QtQuick.Effects
import Ambrosia

// Short string prompt sheet (e.g. Open Stream URL / Rename), pixel-matched to
// macOS 27.3 Music's PromptForShortString.nib (360×103 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string promptLabel: "Prompt:"
    property string valueText: ""
    property var onAccept: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color ctrlPressed: Theme.dark ? "#4a4949" : "#dfdfdf"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function open(label, initial, cb) {
        promptLabel = label || "Prompt:";
        valueText = initial || "";
        onAccept = cb || null;
        visible = true;
        valInput.forceActiveFocus();
        valInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const val = valueText;
        dismiss();
        if (cb)
            cb(val);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 360
        height: 103
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Prompt label (20, 10, 320×16)
        Text {
            x: 20
            y: 10
            width: 320
            height: 16
            text: sheet.promptLabel
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Outer-rim text field (19, 28, 322×24, r=6)
        Rectangle {
            x: 19
            y: 28
            width: 322
            height: 24
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: valInput
                x: 6
                y: 0
                width: parent.width - 12
                height: parent.height
                text: sheet.valueText
                onTextEdited: sheet.valueText = text
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel button (182, 59, 66×24, r=6)
        Rectangle {
            x: 182
            y: 59
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (256, 59, 84×24, r=6)
        Rectangle {
            x: 256
            y: 59
            width: 84
            height: 24
            radius: 6
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
