import QtQuick
import Ambrosia
import Mail

// IMAP / SMTP account setup sheet (Mail ▸ Add Account…).
Rectangle {
    id: sheet
    signal closed()

    anchors.fill: parent
    color: Look.dark ? "#99000000" : "#55000000"
    z: 45

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
        anchors.centerIn: parent
        width: 410
        height: 354
        radius: 20
        color: Look.dark ? "#2a2928" : "#fafafa"
        border.width: 0.5
        border.color: Look.sidebarRim

        Column {
            anchors { fill: parent; margins: 20 }
            spacing: 10

            Text {
                text: "Add Mail Account"
                font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold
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
                        { label: "Custom", name: "", imap: "", smtp: "" },
                    ]
                    Rectangle {
                        required property var modelData
                        width: plbl.implicitWidth + 24; height: 26; radius: 13
                        color: imapIn.text === modelData.imap && modelData.imap !== "" ? Look.accent : Look.pillFill
                        Text {
                            id: plbl
                            anchors.centerIn: parent
                            text: modelData.label
                            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                            color: imapIn.text === modelData.imap && modelData.imap !== "" ? "#ffffff" : Look.ink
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
                property alias placeholder: ph.text
                property alias text: inp.text
                property bool secret: false
                width: parent.width; height: 30; radius: 7
                color: Look.dark ? "#1c1b1a" : "#ffffff"
                border.width: inp.activeFocus ? 2 : 0.5
                border.color: inp.activeFocus ? Look.accent : Look.hairline
                TextInput {
                    id: inp
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: secret ? TextInput.Password : TextInput.Normal
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; clip: true
                }
                Text {
                    id: ph
                    visible: inp.text === ""
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            InputLine { id: nameIn; placeholder: "Account Name (e.g. Google, Work)" }
            InputLine { id: emailIn; placeholder: "Email Address" }
            InputLine { id: imapIn; placeholder: "IMAP Server (e.g. imap.gmail.com:993)" }
            InputLine { id: smtpIn; placeholder: "SMTP Server (e.g. smtp.gmail.com:465)" }
            InputLine { id: passIn; placeholder: "App Password"; secret: true }

            Item {
                width: parent.width; height: 34
                Row {
                    anchors { right: parent.right; bottom: parent.bottom }
                    spacing: 8
                    Rectangle {
                        width: 76; height: 28; radius: 14; color: Look.pillFill
                        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: { sheet.visible = false; sheet.closed(); } }
                    }
                    Rectangle {
                        width: 96; height: 28; radius: 14; color: Look.accent
                        Text { anchors.centerIn: parent; text: "Sign In"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (emailIn.text.trim() === "") return;
                                MailStore.addAccount(nameIn.text, emailIn.text, imapIn.text, smtpIn.text, passIn.text);
                                sheet.visible = false;
                                sheet.closed();
                            }
                        }
                    }
                }
            }
        }
    }
}
