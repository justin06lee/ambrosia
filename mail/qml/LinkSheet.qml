import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Edit ▸ Add Link… (⌘K), pixel-matched to macOS 27.3 Mail's HyperlinkPanel.nib
// (365×152 pt sheet: instruction label, 327×47 URL text box, Remove Link,
// Cancel, and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 365
    implicitHeight: 152
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool canRemove: false
    property alias cardItem: card
    signal applied(string url)
    signal removed()

    readonly property bool canConfirm: urlInput.text.trim().length > 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open(initialUrl, hasExistingLink) {
        urlInput.text = initialUrl || "";
        canRemove = !!hasExistingLink;
        visible = true;
        urlInput.forceActiveFocus();
        urlInput.selectAll();
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        let trimmed = urlInput.text.trim();
        if (trimmed === "") return;
        const low = trimmed.toLowerCase();
        if (/^(javascript|vbscript|data|file):/.test(low)) return;
        if (!/^[a-z][a-z0-9+.-]*:/i.test(trimmed))
            trimmed = "https://" + trimmed;
        visible = false;
        applied(trimmed);
    }

    anchors.fill: parent
    visible: false
    z: 50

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
        anchors.centerIn: sheet.matchNib ? undefined : parent
        anchors.left: sheet.matchNib ? parent.left : undefined
        anchors.top: sheet.matchNib ? parent.top : undefined
        width: 365
        height: 152
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Instruction label (x=20, y=20.5, 13 pt Regular)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5
            width: 325
            text: qsTr("Enter the Internet address (URL) for this link.")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Multi-line URL field (x=19, y=43, w=327, h=47, r=7.5)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 19; y: 43; width: 327; height: 47; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextEdit {
                id: urlInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                anchors.topMargin: 5
                anchors.bottomMargin: 5
                wrapMode: TextEdit.WrapAnywhere
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: TextEdit.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (ev) => { if (inputMethodComposing) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
                Keys.onEnterPressed: (ev) => { if (inputMethodComposing) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            urlInput.forceActiveFocus();
                            urlCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: urlCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: urlInput.canUndo; onTriggered: urlInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: urlInput.canRedo; onTriggered: urlInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: urlInput.selectedText.length > 0; onTriggered: urlInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: urlInput.selectedText.length > 0; onTriggered: urlInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: urlInput.canPaste; onTriggered: urlInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: urlInput.text.length > 0; onTriggered: urlInput.selectAll() }
                }
            }
        }

        // Remove Link button (x=20, y=108, w=101, h=24, r=7)
        Rectangle {
            objectName: "removeLinkBtn"
            anchors.left: parent.left; anchors.leftMargin: 20; y: 108; width: 101; height: 24; radius: 7
            enabled: sheet.canRemove
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Remove Link")
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canRemove ? sheet.btnDisabled
                : remMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#017aff" : sheet.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; if (sheet.canRemove) { sheet.visible = false; sheet.removed(); } }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; if (sheet.canRemove) { sheet.visible = false; sheet.removed(); } }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; if (sheet.canRemove) { sheet.visible = false; sheet.removed(); } }
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -1
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Remove Link")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canRemove ? sheet.bodyInk : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: remMa
                anchors.fill: parent
                enabled: sheet.canRemove
                onClicked: {
                    sheet.visible = false;
                    sheet.removed();
                }
            }
        }

        // Cancel button (x=189, y=108, w=72, h=24, r=7)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left; anchors.leftMargin: 189; y: 108; width: 72; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#017aff" : sheet.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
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
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=273, y=108, w=72, h=24, r=7)
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left; anchors.leftMargin: 273; y: 108; width: 72; height: 24; radius: 7
            enabled: sheet.canConfirm
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canConfirm ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#93b3f7" : sheet.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canConfirm) ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canConfirm ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canConfirm
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
        initialFocus: urlInput
        selectInitialText: true
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
}
