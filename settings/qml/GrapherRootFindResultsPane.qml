import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string title: "Find Results"
    property string variableName: ""
    property string resultText: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 31
        y: 9.5
        text: root.title
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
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
        color: root.dark ? "#2d2c2c" : "#f9f9f9"

        Text {
            visible: root.variableName.length > 0
            x: 12
            y: 23.5
            width: 84
            horizontalAlignment: Text.AlignRight
            text: root.variableName
            color: root.dark ? "#e7e7e7" : "#2c2c2c"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Text {
            x: 100
            y: 23.5
            text: "="
            color: root.dark ? "#e7e7e7" : "#2c2c2c"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Text {
            visible: root.resultText.length > 0
            x: 114
            y: 23.5
            width: 134
            elide: Text.ElideRight
            text: root.resultText
            color: root.dark ? "#e7e7e7" : "#2c2c2c"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
    }
}
