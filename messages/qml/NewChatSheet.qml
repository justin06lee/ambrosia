import QtQuick
import Ambrosia
import Messages

// Start a new iMessage conversation with live iCloud Contacts autocomplete.
Rectangle {
    id: sheet
    signal closed()

    anchors.fill: parent
    color: Look.dark ? "#99000000" : "#55000000"
    z: 45

    function openSheet() {
        toIn.text = "";
        msgIn.text = "";
        visible = true;
        Qt.callLater(() => toIn.forceActiveFocus());
    }

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
        anchors.centerIn: parent
        width: 420
        height: 270
        radius: 20
        color: Look.dark ? "#2a2928" : "#fafafa"
        border.width: 0.5
        border.color: Look.sidebarRim

        Column {
            anchors { fill: parent; margins: 20 }
            spacing: 10

            Text {
                text: "New Message"
                font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold
                color: Look.ink
                renderType: Text.NativeRendering
            }

            Rectangle {
                width: parent.width; height: 32; radius: 8
                color: Look.dark ? "#1c1b1a" : "#ffffff"
                border.width: toIn.activeFocus ? 2 : 0.5
                border.color: toIn.activeFocus ? Look.imessageBlue : Look.hairline
                TextInput {
                    id: toIn
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; clip: true
                }
                Text {
                    visible: toIn.text === ""
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    text: "To: Phone number or Apple ID"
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
                radius: 8
                color: Look.dark ? "#333336" : "#ffffff"
                border.width: 0.5; border.color: Look.sidebarRim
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
                                Text { text: modelData.name; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: ma.containsMouse ? "#ffffff" : Look.ink; renderType: Text.NativeRendering }
                                Text { text: modelData.address; font.family: Theme.uiFont; font.pixelSize: 11; color: ma.containsMouse ? "#e6ffffff" : Look.secondary; elide: Text.ElideRight; renderType: Text.NativeRendering }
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
                width: parent.width; height: 84; radius: 10
                color: Look.dark ? "#1c1b1a" : "#ffffff"
                border.width: msgIn.activeFocus ? 2 : 0.5
                border.color: msgIn.activeFocus ? Look.imessageBlue : Look.hairline
                TextEdit {
                    id: msgIn
                    anchors { fill: parent; margins: 10 }
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink
                }
                Text {
                    visible: msgIn.text === ""
                    x: 10; y: 10
                    text: "iMessage"
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            Item {
                width: parent.width; height: 32
                Row {
                    anchors { right: parent.right; bottom: parent.bottom }
                    spacing: 8
                    Rectangle {
                        width: 76; height: 28; radius: 14; color: Look.pillFill
                        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: { sheet.visible = false; sheet.closed(); } }
                    }
                    Rectangle {
                        width: 82; height: 28; radius: 14; color: Look.imessageBlue
                        Text { anchors.centerIn: parent; text: "Send"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (toIn.text.trim() === "" || msgIn.text.trim() === "") return;
                                MessagesClient.startNewChat(toIn.text, msgIn.text);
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
