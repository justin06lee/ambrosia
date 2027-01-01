import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Short string prompt sheet (e.g. Open Stream URL / Rename), pixel-matched to
// macOS 27.3 Music's PromptForShortString.nib (360×105 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 360
    implicitHeight: 103

    property string promptLabel: qsTr("Prompt:")
    property string valueText: ""
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(label, initial, cb) {
        promptLabel = label || qsTr("Prompt:");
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

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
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
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3b3b3b" : "#d0d0d0")
        clip: true

        // Prompt label (20, 10.5, 320×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 10.5
            width: 320
            height: 16
            text: sheet.promptLabel
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Outer-rim text field (19, 28, 322×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 28
            width: 322
            height: 24
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: valInput
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 0
                height: parent.height
                text: sheet.valueText
                onTextEdited: sheet.valueText = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; promptMenu.open(); }
                }
                Platform.Menu {
                    id: promptMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: valInput.canUndo; onTriggered: valInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: valInput.canRedo; onTriggered: valInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: valInput.selectedText.length > 0; onTriggered: valInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: valInput.selectedText.length > 0; onTriggered: valInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: valInput.canPaste; onTriggered: valInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: valInput.text.length > 0; onTriggered: valInput.selectAll() }
                }
            }
        }

        // Cancel button (182, 59, 66×24, r=7)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left
            anchors.leftMargin: 182
            y: 59
            width: 66
            height: 24
            radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : 0
            border.color: "#017aff"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (256, 59, 84×24, r=7)
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left
            anchors.leftMargin: 256
            y: 59
            width: 84
            height: 24
            radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            border.width: activeFocus ? 2 : 0
            border.color: "#93b3f7"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            color: !sheet.activeControls
                ? (okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill)
                : (okArea.pressed ? sheet.accentPressed : sheet.accentBlue)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
}
