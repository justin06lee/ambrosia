import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Messages

// macOS 26 sheet to connect Ambrosia Messages to a BlueBubbles Server relay.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property string errorText: ""
    signal closed()

    anchors.fill: parent
    color: Look.sheetScrim
    z: 45

    function openSheet() {
        urlIn.text = MessagesClient.serverUrl || "http://relay.local:1234";
        passIn.text = "";
        errorText = "";
        visible = true;
        Qt.callLater(() => urlIn.input.forceActiveFocus());
    }

    Connections {
        target: MessagesClient
        function onConnectFinished(ok, msg) {
            if (!sheet.visible) return;
            if (ok) {
                passIn.text = "";
                sheet.visible = false;
                sheet.closed();
            } else {
                sheet.errorText = msg;
            }
        }
    }

    function dismiss() {
        passIn.text = "";
        sheet.visible = false;
        sheet.closed();
    }
    onVisibleChanged: if (!visible) passIn.text = ""

    function submitConnect() {
        if (MessagesClient.busy || urlIn.text.trim() === "") return;
        sheet.errorText = "";
        MessagesClient.connectServer(urlIn.text, passIn.text);
    }

    MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 430
        height: sheetCol.implicitHeight + 40
        radius: 16
        color: Look.sheetFill
        border.width: 1
        border.color: Look.sheetRim

        MouseArea { anchors.fill: parent }

        Column {
            id: sheetCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 }
            spacing: 12

            Text {
                text: qsTr("Connect iMessage Relay")
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                color: Look.ink
                renderType: Text.NativeRendering
            }
            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: qsTr("Run BlueBubbles Server on a relay host and enter its network address & server password to send and receive blue-bubble iMessages.")
                font.family: Theme.uiFont; font.pixelSize: 12
                color: Look.secondary
                renderType: Text.NativeRendering
            }

            component InputLine: Rectangle {
                id: il
                property alias placeholder: ph.text
                property alias text: inp.text
                property alias input: inp
                property bool secret: false
                signal submitted()
                width: parent.width; height: 28; radius: 6
                color: Look.fieldFill
                border.width: 1
                border.color: inp.activeFocus ? "transparent" : Look.fieldRim
                Rectangle {
                    visible: inp.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: parent.radius + 3
                    color: "transparent"
                    border.width: 3
                    border.color: Look.focusRing
                }
                TextInput {
                    id: inp
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: il.secret ? TextInput.Password : TextInput.Normal
                    Accessible.role: Accessible.EditableText
                    Accessible.name: il.placeholder || (il.secret ? qsTr("Password") : qsTr("Text Field"))
                    Accessible.passwordEdit: il.secret
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; renderType: Text.NativeRendering; selectByMouse: true; clip: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    Keys.onPressed: (event) => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            sheet.dismiss();
                            event.accepted = true;
                        }
                    }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } il.submitted(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } il.submitted(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                mouse.accepted = true;
                                inp.forceActiveFocus();
                                ilCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: ilCtxMenu
                        onAboutToShow: { const w = inp.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                        onAboutToHide: { const w = inp.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                        Platform.MenuItem { text: qsTr("Cut"); visible: !il.secret; enabled: !il.secret && inp.selectedText.length > 0; onTriggered: inp.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); visible: !il.secret; enabled: !il.secret && inp.selectedText.length > 0; onTriggered: inp.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: inp.canPaste; onTriggered: inp.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: inp.text.length > 0; onTriggered: inp.selectAll() }
                    }
                }
                Text {
                    id: ph
                    visible: inp.text === ""
                    anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            InputLine { id: urlIn; placeholder: qsTr("BlueBubbles Server URL (e.g. http://relay.local:1234)"); onSubmitted: passIn.input.forceActiveFocus() }
            InputLine { id: passIn; placeholder: qsTr("BlueBubbles Server Password"); secret: true; onSubmitted: sheet.submitConnect() }

            Text {
                visible: sheet.errorText !== ""
                width: parent.width
                wrapMode: Text.WordWrap
                text: sheet.errorText
                textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"
                renderType: Text.NativeRendering
            }

            Item {
                width: parent.width; height: 32
                Rectangle {
                    visible: MessagesClient.connected
                    anchors { left: parent.left; bottom: parent.bottom }
                    width: 90; height: 24; radius: 12; color: Look.formPush
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Disconnect")
                    border.width: activeFocus ? 2 : 0
                    border.color: Look.focusRing
                    Keys.onSpacePressed: (ev) => { ev.accepted = true; MessagesClient.disconnectServer(); sheet.visible = false; sheet.closed(); }
                    Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; MessagesClient.disconnectServer(); sheet.visible = false; sheet.closed(); }
                    Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; MessagesClient.disconnectServer(); sheet.visible = false; sheet.closed(); }
                    Text { anchors.centerIn: parent; text: qsTr("Disconnect"); font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: "#ff3b30"; renderType: Text.NativeRendering }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            MessagesClient.disconnectServer();
                            sheet.visible = false;
                            sheet.closed();
                        }
                    }
                }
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
                        objectName: "connectBtn"
                        width: 84; height: 24; radius: 12; color: Look.imessageBlue
                        opacity: MessagesClient.busy ? 0.55 : 1
                        enabled: !MessagesClient.busy && urlIn.text.trim() !== ""
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: MessagesClient.busy ? qsTr("Testing connection") : qsTr("Connect")
                        border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                        border.color: activeFocus ? Look.focusRing : Look.fieldRim
                        Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submitConnect(); }
                        Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submitConnect(); }
                        Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submitConnect(); }
                        Text { anchors.centerIn: parent; text: MessagesClient.busy ? qsTr("Testing…") : qsTr("Connect"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !MessagesClient.busy && urlIn.text.trim() !== ""
                            onClicked: sheet.submitConnect()
                        }
                    }
                }
            }
        }
    }

    FocusTrap {
        active: sheet.visible
        target: card
        initialFocus: urlIn.input
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

}
