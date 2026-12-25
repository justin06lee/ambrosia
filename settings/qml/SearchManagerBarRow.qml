// macOS 27.3 Search Manager labeled search bar row (Shortcut.framework/SearchManager, 425x31).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 425
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string labelText: "Search"
    property string query: ""
    signal queryChangedByUser(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 53; width: 47
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.variableAxes: ({ opsz: 14 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 109; y: 3; width: 312; height: 26; radius: 13
        color: root.isDark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        Canvas {
            id: magIcon
            x: 6; y: 5; width: 16; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#a8a8a8" : "#808080"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 4.5, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(10.0, 10.0)
                ctx.lineTo(13.5, 13.5)
                ctx.stroke()
            }
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 26
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextEdited: {
                root.query = text
                root.queryChangedByUser(text)
            }
        }
    }
}
