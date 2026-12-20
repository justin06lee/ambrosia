import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ New Folder (⇧⌘N), pixel-matched to macOS 27.3 Notes'
// ICMLegacyFolderNameSheetController.nib (400×136 pt modal sheet: bold
// "New Folder" heading, "Name:" text field with pre-selected default name,
// Cancel and OK buttons).
Item {
    id: sheet

    property var window: null
    property string heading: "New Folder"
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias folderName: nameInput.text
    property var onAccepted: null

    readonly property bool canSave: nameInput.text.trim().length > 0
    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: Theme.dark ? "#4b4a4a" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color disabledInk: Theme.dark ? "#767575" : "#b8b8b8"

    function ask(titleText, initialName, then) {
        heading = titleText || "New Folder";
        nameInput.text = initialName || "New Folder";
        onAccepted = then;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        const trimmed = nameInput.text.trim();
        if (trimmed === "") return;
        const cb = onAccepted;
        visible = false;
        if (cb) cb(trimmed);
    }

    anchors.fill: parent
    visible: false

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
        width: 400
        height: 136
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

        // Heading: x=20, y=20, 13 pt Bold
        Text {
            x: 20; y: 20; width: 360
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Name:" label: x=20, y=56, 13 pt Regular
        Text {
            x: 20; y: 56
            text: "Name:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // Name field: x=70.5, y=51, w=310.5, h=26, radius=6
        Rectangle {
            x: 70.5; y: 51; width: 310.5; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.dark ? "#4a4a4a" : "#d4d4d4"
                selectedTextColor: sheet.ink
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel: x=212, y=92, w=80, h=24, radius=6
        Rectangle {
            x: 212; y: 92; width: 80; height: 24; radius: 6
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK: x=300, y=92, w=80, h=24, radius=6
        Rectangle {
            x: 300; y: 92; width: 80; height: 24; radius: 6
            color: (!sheet.activeControls || sheet.matchNib) ? sheet.btnFace
                : !sheet.canSave ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib && sheet.canSave) ? 500 : 400
                color: (!sheet.activeControls || sheet.matchNib) ? sheet.bodyInk
                    : sheet.canSave ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canSave
                onClicked: sheet.submit()
            }
        }
    }
}
