// macOS 27.3 Golden Gate Audio MIDI Setup ▸ New MIDI Configuration sheet.
// Pixel-matched against macOS 27.3 MIDIPanel.nib (256×143 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 256
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property string configName: ""

    signal canceled()
    signal accepted(string name)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color mutedText: dark ? "#989797" : "#8b8b8b"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20.5
        y: 21
        text: "Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Name field (x:66.5 y:16 w:170.5 h:26)
    Rectangle {
        x: 66.5
        y: 16
        width: 170.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.configName
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.configName = text
        }
    }

    Text {
        x: 18
        y: 49.5
        width: 220
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "This new configuration will be created with the MIDI interfaces currently connected to your computer."
        color: root.mutedText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.08
    }

    // Cancel (x:82 y:99 w:70 h:24)
    Rectangle {
        x: 82
        y: 99
        width: 70
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK (x:164 y:99 w:72 h:24)
    Rectangle {
        x: 164
        y: 99
        width: 72
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.configName)
        }
    }
}
