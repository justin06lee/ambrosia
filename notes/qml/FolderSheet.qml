import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ New Folder (⇧⌘N), pixel-matched to macOS 27.3 Notes'
// ICMLegacyFolderNameSheetController.nib (400×136 pt modal sheet: bold
// "New Folder" heading, "Name:" text field with pre-selected default name,
// Cancel and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property string heading: qsTr("New Folder")
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias folderName: nameInput.text
    property var onAccepted: null

    readonly property bool canSave: nameInput.text.trim().length > 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dadada"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function ask(titleText, initialName, then) {
        heading = titleText || qsTr("New Folder");
        nameInput.text = initialName || qsTr("New Folder");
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
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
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

        // Heading: x=20, y=20.5, 13 pt Bold
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 360
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Name:" label: x=20, y=56.5, 13 pt Regular
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 56.5
            text: qsTr("Name:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Name field: x=70.5, y=51, w=310.5, h=26, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 70.5; y: 51; width: 310.5; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                anchors.topMargin: 1
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            folderNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: folderNameCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: nameInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: nameInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // Cancel: x=212, y=92, w=80, h=24, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 212; y: 92; width: 80; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK: x=300, y=92, w=80, h=24, radius=7
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 300; y: 92; width: 80; height: 24; radius: 7
            color: (!sheet.activeControls || sheet.matchNib) ? sheet.btnFace
                : !sheet.canSave ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib && sheet.canSave) ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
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

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
