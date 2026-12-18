// ContactsSendUpdatesSheet.qml — Contacts send card updates composer sheet
// Nib: Contacts.app/ABSendUpdatesPanel-win-384x243 (384x246)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 384
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string subjectText: ""
    property string messageText: ""

    signal helpClicked()
    signal cancelClicked()
    signal sendClicked()

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 49.5; y: 16; width: 20.5; height: 16
        horizontalAlignment: Text.AlignRight
        text: "To:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 77; y: 16; width: 231; height: 73
        color: "#ffffff"
        border.width: 1; border.color: root.boxBorder
    }

    Text {
        x: 18; y: 102; width: 52; height: 16
        horizontalAlignment: Text.AlignRight
        text: "Subject:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Item {
        x: 0; y: 99; width: 384; height: 101
        clip: true
        Rectangle {
            x: 76; y: -1; width: 233; height: 26; radius: 6
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.subjectText
                onTextEdited: root.subjectText = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }
        Rectangle {
            x: 77; y: 32; width: 231; height: 68
            color: root.boxBg
            border.width: 1; border.color: root.boxBorder
            TextEdit {
                anchors.fill: parent; anchors.margins: 4
                text: root.messageText
                onTextChanged: root.messageText = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; wrapMode: TextEdit.Wrap; clip: true
            }
        }
    }

    Rectangle {
        x: 15; y: 208.5; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 196; y: 208; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 286; y: 208; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Send"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.sendClicked() }
    }
}
