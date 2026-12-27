import QtQuick
import Ambrosia
import Settings

// Login Password: changing yours, the old one checked by PAM through passwd.
// Left out: a password hint (Linux keeps none) and the help button; Touch
// ID, as there's no fingerprint stack yet.
Page {
    id: page

    SectionHeading {
        first: true
        text: qsTr("Password")
    }
    Box {
        FormRow {
            height: 44
            label: Accounts.passwordSet ? qsTr("A login password has been set for this user.") : qsTr("No login password has been set for this user.")
            PushButton {
                objectName: "passwordOpenChangeBtn"
                text: Accounts.passwordSet ? qsTr("Change…") : qsTr("Set…")
                onClicked: changeSheet.show()
            }
        }
    }

    Sheet {
        id: changeSheet
        settings: page.settings
        sheetWidth: 440
        below: 24

        // Why the last try didn't take, shown under the fields.
        property string problem: ""
        readonly property bool ready: (!Accounts.passwordSet || oldField.text !== "") && newField.text !== ""
            && newField.text === verifyField.text && !Accounts.changingPassword
        function show() {
            oldField.text = "";
            newField.text = "";
            verifyField.text = "";
            problem = "";
            open = true;
            (Accounts.passwordSet ? oldField : newField).forceActiveFocus();
        }
        onOpenChanged: {
            if (!open) {
                oldField.text = "";
                newField.text = "";
                verifyField.text = "";
            }
        }
        onAccepted: {
            if (!ready)
                return;
            problem = "";
            Accounts.changePassword(oldField.text, newField.text);
        }
        Connections {
            target: Accounts
            function onPasswordDone(ok, message) {
                if (!changeSheet.open)
                    return;
                if (ok) {
                    changeSheet.close();
                    return;
                }
                if (message === "old") {
                    changeSheet.problem = qsTr("The old password is incorrect.");
                    oldField.text = "";
                    oldField.forceActiveFocus();
                } else {
                    changeSheet.problem = message;
                    newField.text = "";
                    verifyField.text = "";
                    newField.forceActiveFocus();
                }
            }
        }

        Label {
            text: qsTr("Change Password")
            font.weight: 600
        }
        Box {
            width: parent.width
            FormRow {
                visible: Accounts.passwordSet
                label: qsTr("Old Password")
                NameField {
                    id: oldField
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    KeyNavigation.tab: newField
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    passwordCharacter: "•"
                    Accessible.name: qsTr("Old password")
                }
            }
            FormRow {
                label: qsTr("New Password")
                Row {
                    spacing: 6
                    NameField {
                        id: newField
                        objectName: "changeNewPasswordField"
                        width: 174
                        ring: false
                        activeFocusOnTab: true
                        KeyNavigation.backtab: oldField
                        KeyNavigation.tab: verifyField
                        echoMode: TextInput.Password
                        Accessible.passwordEdit: true
                        passwordCharacter: "•"
                        Accessible.name: qsTr("New password")
                    }
                    PushButton {
                        objectName: "passwordAssistBtn"
                        text: qsTr("Suggest…")
                        onClicked: {
                            pwAssistPane.typeMenuOpen = false;
                            pwAssistPane.applyGenerated(Accounts.suggestPasswordInfo(pwAssistPane.passwordType, pwAssistPane.passwordLength));
                            pwAssistSheet.open = true;
                        }
                    }
                }
            }
            Item {
                visible: newField.text.length > 0
                width: parent.width
                height: 40
                Label {
                    x: Look.boxPadding
                    y: 4
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Strength")
                }
                PasswordStrengthMeterBar {
                    objectName: "changePasswordStrength"
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding
                    y: 4
                    width: 240
                    embedded: true
                    readonly property var evalResult: scorePassword(newField.text)
                    strength: evalResult.strength
                    strengthLabel: evalResult.label
                }
            }
            FormRow {
                label: qsTr("Verify")
                NameField {
                    id: verifyField
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    KeyNavigation.backtab: newField
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    passwordCharacter: "•"
                    Accessible.name: qsTr("Verify")
                }
            }
        }
        Label {
            width: parent.width
            visible: changeSheet.problem !== "" || (verifyField.text !== "" && verifyField.text !== newField.text)
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: changeSheet.problem !== "" ? changeSheet.problem : qsTr("The passwords don't match.")
        }
        leading: [
            Spinner {
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                running: Accounts.changingPassword
                visible: running
            }
        ]
        trailing: [
            PushButton {
                id: cancelPassword
                text: qsTr("Cancel")
                enabled: !Accounts.changingPassword
                onClicked: changeSheet.close()
            },
            PushButton {
                text: qsTr("Change Password")
                primary: true
                enabled: changeSheet.ready
                onClicked: changeSheet.accepted()
            }
        ]
    }

    Sheet {
        id: pwAssistSheet
        objectName: "pwAssistSheetHost"
        settings: page.settings
        sheetWidth: 380
        below: 16
        closeOnEscape: !pwAssistPane.typeMenuOpen
        acceptOnReturn: !pwAssistPane.typeMenuOpen
        onOpenChanged: {
            if (!open) {
                pwAssistPane.typeMenuOpen = false;
                pwAssistPane.generatedEntropyBits = -1;
                pwAssistPane.suggestion = "";
            }
        }
        onAccepted: {
            if (pwAssistPane.typeMenuOpen)
                return;
            if (pwAssistPane.suggestion !== "") {
                newField.text = pwAssistPane.suggestion;
                verifyField.text = pwAssistPane.suggestion;
            }
            close();
        }
        PasswordAssistantPane {
            id: pwAssistPane
            objectName: "pwAssistPane"
            anchors.horizontalCenter: parent.horizontalCenter
            hostedInSheet: true
            dark: Look.dark
            onRegenerateRequested: (kind, len) => {
                applyGenerated(Accounts.suggestPasswordInfo(kind, len));
            }
            onUsePasswordRequested: (pw) => {
                if (pw !== "") {
                    newField.text = pw;
                    verifyField.text = pw;
                }
                pwAssistSheet.close();
            }
            onCancelled: pwAssistSheet.close()
        }
        trailing: [
            PushButton {
                objectName: "pwAssistCancelBtn"
                text: qsTr("Cancel")
                onClicked: pwAssistSheet.close()
            },
            PushButton {
                objectName: "pwAssistUseBtn"
                text: qsTr("Use Password")
                primary: true
                enabled: pwAssistPane.suggestion !== ""
                onClicked: pwAssistSheet.accepted()
            }
        ]
    }
}
