import QtQuick
import Ambrosia 1.0

// Mail Favorites Bar folder menu item — macOS 27.3 Golden Gate
// Mail.app/FavoritesMenuItem.nib (134x21).
Item {
    id: root
    implicitWidth: 134
    implicitHeight: 21

    property bool dark: Theme.dark
    property bool matchNib: false
    property string mailboxName: "Mailbox"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia metallic white/silver folder emblem (16x16 at x=21, y=2.5)
    Canvas {
        id: folderCanvas
        x: 21
        y: 2.5
        width: 16
        height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            // Back tab
            ctx.fillStyle = "#dadada"
            ctx.beginPath()
            ctx.roundedRect(1, 2, 7.5, 4.5, 1.5, 1.5)
            ctx.fill()
            ctx.strokeStyle = "#9a9a9a"
            ctx.lineWidth = 0.7
            ctx.stroke()
            // Folder body
            var g = ctx.createLinearGradient(0, 4, 0, 14.5)
            g.addColorStop(0.0, "#ffffff")
            g.addColorStop(1.0, "#dcdcdc")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(1, 4.2, 14, 10.3, 1.5, 1.5)
            ctx.fill()
            ctx.strokeStyle = "#8a8a8a"
            ctx.lineWidth = 0.75
            ctx.stroke()
        }
    }

    Text {
        x: 41
        y: 2.5
        width: 85
        height: 16
        text: root.mailboxName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
