import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Inspector -> Restore Profile Color accessory bar
// (TTInspector.nib, 200x36).
Item {
    id: root
    implicitWidth: 200
    implicitHeight: 36

    property bool dark: Theme.dark
    signal restoreClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressed: dark ? "#404040" : "#d4d4d4"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20; y: 8; width: 128.5; height: 20; radius: 5
        color: ma.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Restore Profile Color"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: root.restoreClicked()
        }
    }
}
