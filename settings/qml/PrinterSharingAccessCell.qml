// macOS 27.3 System Settings Printer Sharing user permission popup cell — pixel-matched to
// Sharing PrinterService-view-100x26 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 100
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var permissions: ["Can Print", "No Access"]
    property int currentIndex: 0

    signal permissionSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 8.5
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 24
        text: root.permissions[root.currentIndex] || "Can Print"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Canvas {
        id: chev
        x: 84.5
        y: 7.5
        width: 11
        height: 11
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#e5e5e5" : "#262626"
            ctx.lineWidth = 1.45
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.4, 4.2)
            ctx.lineTo(5.5, 1.1)
            ctx.lineTo(8.6, 4.2)
            ctx.moveTo(2.4, 6.8)
            ctx.lineTo(5.5, 9.9)
            ctx.lineTo(8.6, 6.8)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { chev.requestPaint() }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.currentIndex = (root.currentIndex + 1) % root.permissions.length
            root.permissionSelected(root.currentIndex, root.permissions[root.currentIndex])
        }
    }
}
