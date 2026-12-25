// macOS 27 AudioUnit Generic View header cell (AUGenericViewHeaderCell-view-414x28).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 414
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string manufacturer: "Manufacturer"
    property string unitName: "Name"
    property string versionText: "Version"

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 1
        spacing: 3

        Text {
            text: root.manufacturer
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        Text {
            text: root.unitName
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        Text {
            text: root.versionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }
    }
}
