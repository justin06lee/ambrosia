import QtQuick
import Ambrosia
import Mail

// macOS 26 Mail Compose overlay sheet (To, Cc, Subject, Body, Save Draft, Send).
Rectangle {
    id: sheet
    property string draftId: ""
    property string initialTo: ""
    property string initialSubject: ""
    property string initialBody: ""
    property string errorText: ""
    signal closed()

    anchors.fill: parent
    color: Look.dark ? "#99000000" : "#55000000"
    z: 40

    function openWith(toAddr, subj, bodyText, dId) {
        draftId = dId || "";
        toField.text = toAddr || "";
        ccField.text = "";
        subjField.text = subj || "";
        bodyEdit.text = bodyText || "";
        errorText = "";
        visible = true;
        Qt.callLater(() => (toAddr ? bodyEdit : toField).forceActiveFocus());
    }

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
        anchors.centerIn: parent
        width: 560
        height: 440
        radius: 20
        color: Look.dark ? "#2a2928" : "#fafafa"
        border.width: 0.5
        border.color: Look.sidebarRim

        Column {
            anchors { fill: parent; margins: 20 }
            spacing: 10

            Item {
                width: parent.width; height: 28
                Text {
                    text: "New Message"
                    font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold
                    color: Look.ink
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Rectangle {
                        width: 72; height: 26; radius: 13
                        color: Look.pillFill
                        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: { sheet.visible = false; sheet.closed(); } }
                    }
                    Rectangle {
                        width: 86; height: 26; radius: 13
                        color: Look.pillFill
                        Text { anchors.centerIn: parent; text: "Save Draft"; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                MailStore.saveDraft(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text);
                                sheet.visible = false;
                                sheet.closed();
                            }
                        }
                    }
                    Rectangle {
                        width: 72; height: 26; radius: 13
                        color: Look.accent
                        Text { anchors.centerIn: parent; text: "Send"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                const err = MailStore.sendMessage(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text);
                                if (err !== "") { sheet.errorText = err; return; }
                                sheet.visible = false;
                                sheet.closed();
                            }
                        }
                    }
                }
            }

            component FieldRow: Item {
                property alias label: lbl.text
                property alias input: ti
                width: parent.width; height: 30
                Text { id: lbl; width: 62; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.secondary; renderType: Text.NativeRendering }
                TextInput {
                    id: ti
                    anchors { left: lbl.right; right: parent.right; verticalCenter: parent.verticalCenter }
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; selectionColor: Look.accentSoft; clip: true
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: Look.hairline }
            }

            FieldRow { id: toRow; label: "To:"; property alias text: toRow.input.text }
            // Live CardDAV iCloud Contacts autocomplete dropdown under To:
            Rectangle {
                id: contactDrop
                readonly property var matches: toRow.input.activeFocus ? MailStore.searchContacts(toRow.text) : []
                visible: matches.length > 0
                width: parent.width
                height: matches.length * 30 + 8
                radius: 10
                color: Look.dark ? "#343332" : "#ffffff"
                border.width: 0.5
                border.color: Look.sidebarRim
                z: 10

                Column {
                    anchors { fill: parent; margins: 4 }
                    Repeater {
                        model: contactDrop.matches
                        Rectangle {
                            required property var modelData
                            width: parent.width; height: 30; radius: 6
                            color: cma.containsMouse ? Look.accent : "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                spacing: 8
                                Text {
                                    text: modelData.name
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                                    color: cma.containsMouse ? "#ffffff" : Look.ink
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    text: "<" + modelData.email + ">"
                                    font.family: Theme.uiFont; font.pixelSize: 12
                                    color: cma.containsMouse ? "#e6ffffff" : Look.secondary
                                    elide: Text.ElideRight
                                    renderType: Text.NativeRendering
                                }
                            }
                            MouseArea {
                                id: cma
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    toRow.input.text = modelData.email;
                                    subjRow.input.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
            FieldRow { id: ccRow; label: "Cc:"; property alias text: ccRow.input.text }
            FieldRow { id: subjRow; label: "Subject:"; property alias text: subjRow.input.text }

            property alias toField: toRow.input
            property alias ccField: ccRow.input
            property alias subjField: subjRow.input

            Text {
                visible: sheet.errorText !== ""
                text: sheet.errorText
                font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"
                renderType: Text.NativeRendering
            }

            Flickable {
                width: parent.width
                height: 230
                contentHeight: Math.max(height, bodyEdit.implicitHeight + 16)
                clip: true
                TextEdit {
                    id: bodyEdit
                    width: parent.width
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: Look.ink; selectionColor: Look.accentSoft
                    wrapMode: TextEdit.Wrap
                }
            }
        }
    }
    property alias toField: toRow.input
    property alias ccField: ccRow.input
    property alias subjField: subjRow.input
}
