import QtQuick
import Ambrosia
import Messages

// macOS 26 sheet to connect Ambrosia Messages to BlueBubbles Server on your Mac (e.g. charizard over Tailscale).
Rectangle {
    id: sheet
    property string errorText: ""
    signal closed()

    anchors.fill: parent
    color: Look.dark ? "#99000000" : "#55000000"
    z: 45

    function openSheet() {
        urlIn.text = MessagesClient.serverUrl || "http://charizard:1234";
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
                sheet.visible = false;
                sheet.closed();
            } else {
                sheet.errorText = msg;
            }
        }
    }

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
        anchors.centerIn: parent
        width: 430
        height: 300
        radius: 20
        color: Look.dark ? "#2a2928" : "#fafafa"
        border.width: 0.5
        border.color: Look.sidebarRim

        Column {
            anchors { fill: parent; margins: 22 }
            spacing: 12

            Text {
                text: "Connect Mac iMessage Relay"
                font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold
                color: Look.ink
                renderType: Text.NativeRendering
            }
            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: "Run BlueBubbles Server on your Mac mini (charizard) and enter its Tailscale address & server password to send and receive real blue-bubble iMessages."
                font.family: Theme.uiFont; font.pixelSize: 12
                color: Look.secondary
                renderType: Text.NativeRendering
            }

            component InputLine: Rectangle {
                property alias placeholder: ph.text
                property alias text: inp.text
                property alias input: inp
                property bool secret: false
                width: parent.width; height: 32; radius: 8
                color: Look.dark ? "#1c1b1a" : "#ffffff"
                border.width: inp.activeFocus ? 2 : 0.5
                border.color: inp.activeFocus ? Look.imessageBlue : Look.hairline
                TextInput {
                    id: inp
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: secret ? TextInput.Password : TextInput.Normal
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; clip: true
                }
                Text {
                    id: ph
                    visible: inp.text === ""
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                    renderType: Text.NativeRendering
                }
            }

            InputLine { id: urlIn; placeholder: "BlueBubbles Server URL (e.g. http://charizard:1234)" }
            InputLine { id: passIn; placeholder: "BlueBubbles Server Password"; secret: true }

            Text {
                visible: sheet.errorText !== ""
                width: parent.width
                wrapMode: Text.WordWrap
                text: sheet.errorText
                font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"
                renderType: Text.NativeRendering
            }

            Item {
                width: parent.width; height: 36
                Rectangle {
                    visible: MessagesClient.connected
                    anchors { left: parent.left; bottom: parent.bottom }
                    width: 96; height: 28; radius: 14; color: Look.pillFill
                    Text { anchors.centerIn: parent; text: "Disconnect"; font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"; renderType: Text.NativeRendering }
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
                    spacing: 8
                    Rectangle {
                        width: 76; height: 28; radius: 14; color: Look.pillFill
                        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: { sheet.visible = false; sheet.closed(); } }
                    }
                    Rectangle {
                        width: 96; height: 28; radius: 14; color: Look.imessageBlue
                        opacity: MessagesClient.busy ? 0.55 : 1
                        Text { anchors.centerIn: parent; text: MessagesClient.busy ? "Testing…" : "Connect"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !MessagesClient.busy && urlIn.text.trim() !== ""
                            onClicked: {
                                sheet.errorText = "";
                                MessagesClient.connectServer(urlIn.text, passIn.text);
                            }
                        }
                    }
                }
            }
        }
    }
}
