// macOS 27.3 Golden Gate Photos Welcome empty library pane (IPXPhotosWelcomeViewController-view-852x553).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 852
    implicitHeight: 553

    property bool dark: Theme.dark
    property alias isDark: root.dark

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 184
        text: "Welcome to Photos"
        font.family: Theme.uiFont
        font.pixelSize: 36
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 36 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 235
        text: "To get started with Photos, do any of the following:"
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 18 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    // 4 monochrome vector icons (camera, drag-drop, import-menu, iCloud)
    Canvas {
        id: iconsCanvas
        x: 160
        y: 318
        width: 532
        height: 24
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var col = root.dark ? "#565656" : "#b6b6b6"
            ctx.strokeStyle = col
            ctx.fillStyle = col
            ctx.lineWidth = 1.1
            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            // 1. Camera icon at local x=18 (global 178)
            ctx.beginPath()
            ctx.roundedRect(10.5, 6.5, 15.0, 10.0, 2.0, 2.0)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(14.5, 6.5)
            ctx.lineTo(15.8, 4.5)
            ctx.lineTo(20.2, 4.5)
            ctx.lineTo(21.5, 6.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(18.0, 11.5, 2.8, 0, Math.PI * 2)
            ctx.stroke()

            // 2. Drag pictures icon at local x=183.5 (global 343.5)
            ctx.setLineDash([2, 1.5])
            ctx.strokeRect(176.5, 4.5, 9.5, 9.5)
            ctx.setLineDash([])
            ctx.strokeRect(180.5, 8.0, 9.5, 8.5)

            // 3. Import from File menu icon at local x=348.5 (global 508.5)
            ctx.beginPath()
            ctx.roundedRect(341.0, 5.0, 15.0, 11.5, 1.5, 1.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(343.5, 8.0); ctx.lineTo(353.5, 8.0)
            ctx.moveTo(343.5, 11.0); ctx.lineTo(351.0, 11.0)
            ctx.moveTo(343.5, 14.0); ctx.lineTo(349.5, 14.0)
            ctx.stroke()

            // 4. iCloud icon at local x=513.5 (global 673.5)
            ctx.beginPath()
            ctx.moveTo(509.0, 15.5)
            ctx.lineTo(518.5, 15.5)
            ctx.arc(518.5, 12.8, 2.7, Math.PI * 0.5, -Math.PI * 0.45, true)
            ctx.arc(514.2, 9.8, 4.2, -Math.PI * 0.1, Math.PI * 1.15, true)
            ctx.arc(509.0, 12.8, 2.7, -Math.PI * 0.65, Math.PI * 0.5, true)
            ctx.closePath()
            ctx.stroke()
        }
    }

    Text {
        x: 98
        y: 360.5
        width: 160
        horizontalAlignment: Text.AlignHCenter
        text: "Connect a camera or\nmemory card."
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Text {
        x: 263.5
        y: 360.5
        width: 160
        horizontalAlignment: Text.AlignHCenter
        text: "Drag pictures directly\ninto Photos."
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Text {
        x: 428.5
        y: 360.5
        width: 160
        horizontalAlignment: Text.AlignHCenter
        text: "Choose Import from the\nFile menu."
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Text {
        x: 593.5
        y: 360.5
        width: 160
        horizontalAlignment: Text.AlignHCenter
        text: "Turn on iCloud Photos\nin Settings."
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }
}
