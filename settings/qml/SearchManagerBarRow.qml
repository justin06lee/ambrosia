// macOS 26 Search Manager labeled search bar row (SearchManager-view-425x31).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 425
    implicitHeight: 31

    property bool isDark: Theme.dark
    property string labelText: "Search"
    property string query: ""
    signal queryChangedByUser(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20; width: 81
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 109; y: 3; width: 312; height: 26; radius: 13
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        Canvas {
            id: magIcon
            x: 6; y: 5; width: 16; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#9a9a9a" : "#707070"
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
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onTextEdited: {
                root.query = text
                root.queryChangedByUser(text)
            }
        }
    }
}
