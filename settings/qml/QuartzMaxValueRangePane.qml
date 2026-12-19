import QtQuick
import Ambrosia

// macOS 26 Quartz Composer — Splitter > Maximum / Minimum Value tab (248×158)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string maximumValue: ""
    property string minimumValue: ""

    signal valuesEdited(string maximum, string minimum)

    implicitWidth: 248
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    clip: true
    color: dk ? "#1e1e1e" : "#ffffff"

    // Row 0: Maximum Value
    Text {
        x: 0
        y: 3.5
        width: 112
        horizontalAlignment: Text.AlignRight
        text: qsTr("Maximum Value:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 119
        y: -1
        width: 116
        height: 21
        radius: 5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.maximumValue
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 119
        y: 24
        width: 116
        height: 21
        radius: 5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.minimumValue
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            onTextEdited: {
                root.minimumValue = text
                root.valuesEdited(root.maximumValue, root.minimumValue)
            }
        }
    }
}
