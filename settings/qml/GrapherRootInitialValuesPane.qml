import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string title: "Initial Values"
    property string variableName: ""
    property string valueText: ""
    signal valueEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 31
        y: 9.5
        text: root.title
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 63
        radius: 14
        color: root.dk ? "#252525" : "#eeeeee"

        Text {
            visible: root.variableName.length > 0
            x: 12
            y: 23.5
            width: 84
            horizontalAlignment: Text.AlignRight
            text: root.variableName
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Text {
            x: 100
            y: 23.5
            text: "="
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 113.5
            y: 18.5
            width: 135.5
            height: 26
            radius: 6.5
            color: root.dk ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dk ? "#393939" : "#cacaca"

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.valueText
                color: root.dk ? "#e1e1e1" : "#212121"
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.QtRendering
                clip: true
                onTextEdited: {
                    root.valueText = text
                    root.valueEdited(text)
                }
            }
        }
    }
}
