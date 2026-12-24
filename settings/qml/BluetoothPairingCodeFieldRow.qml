import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 274
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string pairingCode: "0000"
    signal pairingCodeEdited(string code)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 11
        text: "Code:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 48.0; y: 6; width: 76.0; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.pairingCode
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true; renderType: Text.NativeRendering
            onTextEdited: { root.pairingCode = text; root.pairingCodeEdited(text) }
        }
    }
}
