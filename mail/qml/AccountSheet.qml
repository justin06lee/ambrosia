import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// IMAP / SMTP account setup sheet (Mail ▸ Add Account…).
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    signal closed()

    anchors.fill: parent
    color: Look.sheetScrim
    z: 45

    function dismiss() {
        passIn.text = "";
        sheet.visible = false;
        sheet.closed();
    }
    onVisibleChanged: if (!visible) passIn.text = ""

    function submitSignIn() {
        if (emailIn.text.trim() === "") {
            emailIn.input.forceActiveFocus();
            return;
        }
        MailStore.addAccount(nameIn.text, emailIn.text, imapIn.text, smtpIn.text, passIn.text);
        sheet.dismiss();
    }

    MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 410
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
                text: qsTr("Add Mail Account")
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                color: Look.ink
                renderType: Text.NativeRendering
            }

            // Quick provider presets (iCloud uses official IMAP/SMTP + App-Specific Password)
            Row {
                spacing: 8
                Repeater {
                    model: [
                        { label: "iCloud", name: "iCloud", imap: "imaps://imap.mail.me.com:993", smtp: "smtp://smtp.mail.me.com:587" },
                        { label: "Gmail", name: "Google", imap: "imaps://imap.gmail.com:993", smtp: "smtps://smtp.gmail.com:465" },
                        { label: qsTr("Custom"), name: "", imap: "", smtp: "" },
                    ]
                    Rectangle {
                        required property var modelData
                        readonly property bool chosen: imapIn.text === modelData.imap && modelData.imap !== ""
                        width: plbl.implicitWidth + 22; height: 24; radius: 12
                        color: chosen ? Look.accent : Look.formPush
                        Text {
                            id: plbl
                            anchors.centerIn: parent
                            text: modelData.label
                            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                            color: parent.chosen ? "#ffffff" : Look.ink
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                nameIn.text = modelData.name;
                                imapIn.text = modelData.imap;
                                smtpIn.text = modelData.smtp;
                            }
                        }
                    }
                }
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

            InputLine { id: nameIn; placeholder: qsTr("Account Name (e.g. Google, Work)"); onSubmitted: emailIn.input.forceActiveFocus() }
            InputLine { id: emailIn; placeholder: qsTr("Email Address"); onSubmitted: imapIn.input.forceActiveFocus() }
            InputLine { id: imapIn; placeholder: qsTr("IMAP Server (e.g. imap.gmail.com:993)"); onSubmitted: smtpIn.input.forceActiveFocus() }
            InputLine { id: smtpIn; placeholder: qsTr("SMTP Server (e.g. smtp.gmail.com:465)"); onSubmitted: passIn.input.forceActiveFocus() }
            InputLine { id: passIn; placeholder: qsTr("App Password"); secret: true; onSubmitted: sheet.submitSignIn() }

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
                        objectName: "signInBtn"
                        width: 84; height: 24; radius: 12; color: Look.accent
                        opacity: emailIn.text.trim() !== "" ? 1 : 0.45
                        enabled: emailIn.text.trim() !== ""
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Sign In")
                        border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                        border.color: activeFocus ? Look.focusRing : Look.fieldRim
                        Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submitSignIn(); }
                        Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submitSignIn(); }
                        Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submitSignIn(); }
                        Text { anchors.centerIn: parent; text: qsTr("Sign In"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            enabled: emailIn.text.trim() !== ""
                            onClicked: sheet.submitSignIn()
                        }
                    }
                }
            }
        }
    }

    FocusTrap {
        active: sheet.visible
        target: card
        initialFocus: nameIn.input
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

}
