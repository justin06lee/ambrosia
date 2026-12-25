import QtQuick
import Ambrosia

// macOS 27.3 Quartz Composer — Splitter > Maximum / Minimum Value tab (248×158)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string maximumValue: ""
    property string minimumValue: ""

    signal valuesEdited(string maximum, string minimum)

    implicitWidth: 248
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    clip: true
    color: dark ? "#242222" : "#ffffff"

    // Row 0: Maximum Value
    Text {
        x: 0
        y: 3.5
        width: 112
        horizontalAlignment: Text.AlignRight
        text: qsTr("Maximum Value:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Normal
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 119
        y: -1
        width: 116
        height: 21
        radius: 5
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.maximumValue
            color: root.dark ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            onTextEdited: {
                root.maximumValue = text
                root.valuesEdited(root.maximumValue, root.minimumValue)
            }
        }
    }

    // Row 1: Minimum Value
    Text {
        x: 0
        y: 28.5
        width: 112
        horizontalAlignment: Text.AlignRight
        text: qsTr("Minimum Value:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Normal
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 119
        y: 24
        width: 116
        height: 21
        radius: 5
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.minimumValue
            color: root.dark ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            onTextEdited: {
                root.minimumValue = text
                root.valuesEdited(root.maximumValue, root.minimumValue)
            }
        }
    }
}
