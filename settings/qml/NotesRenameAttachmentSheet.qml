import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 418
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string attachmentName: ""
    signal cancelRequested()
    signal saveRequested(string name)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 32; y: 21
        text: "Rename"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Name input field (31, 43, 368x26, r=6)
    Rectangle {
        x: 31; y: 43; width: 368; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.attachmentName
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true; renderType: Text.NativeRendering
            onTextEdited: root.attachmentName = text
            onAccepted: root.saveRequested(root.attachmentName)
        }
    }

    // Cancel button (254, 86, 66x24, r=6)
    Rectangle {
        x: 254; y: 86; width: 66; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    // Save button (332, 86, 66x24, r=6)
    Rectangle {
        x: 332; y: 86; width: 66; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Save"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveRequested(root.attachmentName) }
    }
}
