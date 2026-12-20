import QtQuick
import QtQuick.Effects
import Ambrosia

// Rename sheet (Folder / Attachment), pixel-matched to macOS 27.3 Notes'
// ICMAttachmentRenameWindowController.nib (418×130 pt modal sheet:
// bold "Rename" heading, 368×26 text field, Cancel and Save buttons).
Item {
    id: sheet

    property var window: null
    property string heading: "Rename"
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property var onAccepted: null

    readonly property bool canSave: nameInput.text.trim().length > 0
    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#4b4a4a" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color disabledInk: Theme.dark ? "#767575" : "#b8b8b8"

    function ask(initialName, then, titleText) {
        heading = titleText || "Rename";
        nameInput.text = initialName || "";
        onAccepted = then || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        onAccepted = null;
        visible = false;
    }

    function submit() {
        const trimmed = nameInput.text.trim();
        if (trimmed === "") return;
        const cb = onAccepted;
        onAccepted = null;
        visible = false;
        if (cb) cb(trimmed);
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
        width: 418
        height: 130
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Bold "Rename" heading (x=32, y=20.5, 13 pt Bold — cap-height y=23.5)
        Text {
            x: 32; y: 20.5; width: 356
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Name field (x=31, y=43, w=368, h=26, r=7.5)
        Rectangle {
            x: 31; y: 43; width: 368; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel button (x=254, y=86, w=66.5, h=24, r=6.5)
        Rectangle {
            x: 254; y: 86; width: 66.5; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Save button (x=332, y=86, w=66.5, h=24, r=6.5)
        Rectangle {
            x: 332; y: 86; width: 66.5; height: 24; radius: 6.5
            color: (!sheet.activeControls || sheet.matchNib) ? sheet.btnFace
                : !sheet.canSave ? sheet.btnDisabled
                : saveMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "Save"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib && sheet.canSave) ? 500 : 400
                color: (!sheet.activeControls || sheet.matchNib) ? sheet.bodyInk
                    : sheet.canSave ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: saveMa
                anchors.fill: parent
                enabled: sheet.canSave
                onClicked: sheet.submit()
            }
        }
    }
}
