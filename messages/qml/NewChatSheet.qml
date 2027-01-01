import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Messages

// Start a new iMessage conversation with live iCloud Contacts autocomplete.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    signal closed()

    anchors.fill: parent
    color: Look.sheetScrim
    z: 45

    function openSheet(initialTo, initialBody) {
        toIn.text = initialTo ? String(initialTo) : "";
        msgIn.text = initialBody ? String(initialBody) : "";
        visible = true;
        Qt.callLater(() => {
            if (toIn.text.trim() !== "")
                msgIn.forceActiveFocus();
            else
                toIn.forceActiveFocus();
        });
    }

    function dismiss() {
        sheet.visible = false;
        sheet.closed();
    }

    function sendMessage() {
        if (toIn.text.trim() === "" || msgIn.text.trim() === "") return;
        MessagesClient.startNewChat(toIn.text, msgIn.text);
        sheet.dismiss();
    }

    MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 420
        height: sheetCol.implicitHeight + 40
        radius: 16
        color: Look.sheetFill
        border.width: 1
        border.color: Look.sheetRim

        MouseArea { anchors.fill: parent }

        Column {
            id: sheetCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 }
            spacing: 10

            Text {
                width: parent.width
                text: qsTr("New Message")
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                color: Look.ink
                renderType: Text.NativeRendering
            }

            Rectangle {
                width: parent.width; height: 28; radius: 6
                color: Look.fieldFill
                border.width: 1
                border.color: toIn.activeFocus ? "transparent" : Look.fieldRim
                Rectangle {
                    visible: toIn.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: parent.radius + 3
                    color: "transparent"
                    border.width: 3
                    border.color: Look.focusRing
                }
                TextInput {
                    id: toIn
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        if (drop.matches.length > 0 && toIn.text.trim() !== drop.matches[0].address)
                            toIn.text = drop.matches[0].address;
                        msgIn.forceActiveFocus();
                    }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } msgIn.forceActiveFocus(); }
                    Keys.onTabPressed: msgIn.forceActiveFocus()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                toIn.forceActiveFocus();
                                toCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: toCtxMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: toIn.canUndo; onTriggered: toIn.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: toIn.canRedo; onTriggered: toIn.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: toIn.selectedText.length > 0; onTriggered: toIn.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: toIn.selectedText.length > 0; onTriggered: toIn.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: toIn.canPaste; onTriggered: toIn.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: toIn.text.length > 0; onTriggered: toIn.selectAll() }
                    }
                }
                Text {
                    visible: toIn.text === ""
                    anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("To: Phone number or Apple ID")
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            // CardDAV iCloud Contacts autocomplete
            Rectangle {
                id: drop
                readonly property var matches: toIn.activeFocus ? MessagesClient.searchContacts(toIn.text) : []
                visible: matches.length > 0
                width: parent.width
                height: Math.min(120, matches.length * 28 + 6)
                radius: 10
                color: Look.sheetFill
                border.width: 1; border.color: Look.sheetRim
                clip: true

                Column {
                    anchors { fill: parent; margins: 3 }
                    Repeater {
                        model: drop.matches
                        Rectangle {
                            required property var modelData
                            width: parent.width; height: 28; radius: 6
                            color: ma.containsMouse ? Look.imessageBlue : "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                spacing: 6
                                Text { text: modelData.name; textFormat: Text.PlainText; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: ma.containsMouse ? "#ffffff" : Look.ink; renderType: Text.NativeRendering }
                                Text { text: modelData.address; textFormat: Text.PlainText; font.family: Theme.uiFont; font.pixelSize: 11; color: ma.containsMouse ? "#e6ffffff" : Look.secondary; elide: Text.ElideRight; renderType: Text.NativeRendering }
                            }
                            MouseArea {
                                id: ma
                                anchors.fill: parent; hoverEnabled: true
                                onClicked: { toIn.text = modelData.address; msgIn.forceActiveFocus(); }
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width; height: 84; radius: 8
                color: Look.fieldFill
                border.width: 1
                border.color: msgIn.activeFocus ? "transparent" : Look.fieldRim
                Rectangle {
                    visible: msgIn.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: parent.radius + 3
                    color: "transparent"
                    border.width: 3
                    border.color: Look.focusRing
                }
                TextEdit {
                    id: msgIn
                    anchors { fill: parent; margins: 8 }
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Look.ink
                    selectByMouse: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        if (event.modifiers & Qt.ShiftModifier) {
                            event.accepted = false;
                            return;
                        }
                        sheet.sendMessage();
                        event.accepted = true;
                    }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.sendMessage(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                msgIn.forceActiveFocus();
                                msgCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: msgCtxMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: msgIn.canUndo; onTriggered: msgIn.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: msgIn.canRedo; onTriggered: msgIn.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: msgIn.selectedText.length > 0; onTriggered: msgIn.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: msgIn.selectedText.length > 0; onTriggered: msgIn.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: msgIn.canPaste; onTriggered: msgIn.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: msgIn.text.length > 0; onTriggered: msgIn.selectAll() }
                    }
                }
                Text {
                    visible: msgIn.text === ""
                    anchors.left: parent.left; anchors.leftMargin: 8; y: 8
                    text: "iMessage"
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            Item {
                width: parent.width; height: 32
                Row {
                    anchors { right: parent.right; bottom: parent.bottom }
                    spacing: 10
                    Rectangle {
                        objectName: "cancelBtn"
                        width: 76; height: 24; radius: 12; color: Look.formPush
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Cancel")
                        border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                        border.color: activeFocus ? Look.focusRing : Look.fieldRim
                        Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
                        Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
                        Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
                        Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
                    }
                    Rectangle {
                        objectName: "sendBtn"
                        readonly property bool canSend: toIn.text.trim() !== "" && msgIn.text.trim() !== ""
                        width: 76; height: 24; radius: 12; color: Look.imessageBlue
                        opacity: canSend ? 1 : 0.45
                        enabled: canSend
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Send")
                        border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                        border.color: activeFocus ? Look.focusRing : Look.fieldRim
                        Keys.onSpacePressed: (ev) => { ev.accepted = true; if (canSend) sheet.sendMessage(); }
                        Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; if (canSend) sheet.sendMessage(); }
                        Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; if (canSend) sheet.sendMessage(); }
                        Text { anchors.centerIn: parent; text: qsTr("Send"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            enabled: parent.canSend
                            onClicked: sheet.sendMessage()
                        }
                    }
                }
            }
        }
    }

    FocusTrap {
        active: sheet.visible
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

}
