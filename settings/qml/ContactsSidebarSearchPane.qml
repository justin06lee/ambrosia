import QtQuick
import Ambrosia

// macOS 26 Contacts Sidebar Search Pane — pixel-matched to ABCleanWindow-view-281x383 (281x383pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string searchQuery: ""

    width: 281
    height: 383
    implicitWidth: 281
    implicitHeight: 383
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        x: 9
        y: 12
        width: 263
        height: 26
        radius: 13
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Canvas {
            id: searchGlass
            x: 7
            y: 5
            width: 16
            height: 16
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#9e9e9e" : "#767676"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.8, 6.8, 4.3, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(10.0, 10.0)
                ctx.lineTo(13.4, 13.4)
                ctx.stroke()
            }
        }

        TextInput {
            id: searchInput
            x: 25
            y: 4
            width: parent.width - 36
            height: 18
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: searchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#9e9e9e" : "#767676"
            }
        }
    }
}
