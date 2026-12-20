import QtQuick
import Ambrosia

// macOS 27.3 Contacts Sidebar Search Pane — pixel-matched to ABCleanWindow.nib (281×383 pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string searchQuery: ""

    width: 281
    height: 383
    implicitWidth: 281
    implicitHeight: 383
    color: dark ? "#242222" : "#ffffff"

    // Lower sidebar NSVisualEffectView ground (y: 50..383)
    Rectangle {
        x: 0
        y: 50
        width: parent.width
        height: parent.height - 50
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 9
        y: 12
        width: 263
        height: 26
        radius: 13
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#323131" : "#efefef"

        Canvas {
            id: searchGlass
            x: 11
            y: 5
            width: 16
            height: 16
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#a6a6a6" : "#929292"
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
            x: 35
            y: 4
            width: parent.width - 46
            height: 18
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: searchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#a6a6a6" : "#929292"
            }
        }
    }
}
