// macOS 27.3 Quartz Composer Input Splitter Number Port tab pane (QCSplitterUI-NumberPort_t0i1-248x232).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 248
    implicitHeight: 232

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string minimalValue: ""
    property string maximalValue: ""

    signal rangeEdited(string minVal, string maxVal)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 6
        y: 23.5
        width: 86
        horizontalAlignment: Text.AlignRight
        text: "Minimal Value:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 98
        y: 19
        width: 77
        height: 21
        radius: 5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.minimalValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.minimalValue = text
                root.rangeEdited(root.minimalValue, root.maximalValue)
            }
        }
    }

    Text {
        x: 6
        y: 48.5
        width: 86
        horizontalAlignment: Text.AlignRight
        text: "Maximal Value:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 98
        y: 44
        width: 77
        height: 21
        radius: 5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.maximalValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.maximalValue = text
                root.rangeEdited(root.minimalValue, root.maximalValue)
            }
        }
    }

    Rectangle {
        x: 5
        y: 71.5
        width: 238
        height: 1
        color: root.dark ? "#424242" : "#eaeaea"
    }

    Text {
        x: 4
        y: 81.5
        width: 240
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        text: "In the case of numerical types, if you do not\nwant to specify a minimal or maximal\nacceptable value, enter \"NaN\"."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
