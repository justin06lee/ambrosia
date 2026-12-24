import QtQuick
import Ambrosia

// AppKit Standard About Application Panel (AppKit.framework/NSSystemInfoPanel.nib, 284x252).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 284
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string appName: ""
    property string versionText: ""
    property string creditsText: ""
    property string copyrightText: ""

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#b4b4b4" : "#5c5c5c"
    readonly property color wellBorder: dk ? "#3a3939" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 sky-blue folder/app emblem (110, 8, 64x64)
    Canvas {
        x: 110
        y: 8
        width: 64
        height: 64
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bg = ctx.createLinearGradient(0, 8, 0, 56)
            bg.addColorStop(0.0, "#5cc5f6")
            bg.addColorStop(1.0, "#2da5e4")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(22, 8)
            ctx.quadraticCurveTo(25, 8, 27, 11)
            ctx.lineTo(29, 13)
            ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17)
            ctx.lineTo(58, 52)
            ctx.quadraticCurveTo(58, 56, 54, 56)
            ctx.lineTo(10, 56)
            ctx.quadraticCurveTo(6, 56, 6, 52)
            ctx.closePath()
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd2fb")
            fg.addColorStop(1.0, "#3cb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(6, 17, 52, 39, 4, 4)
            ctx.fill()

            ctx.fillStyle = "rgba(255, 255, 255, 0.35)"
            ctx.fillRect(9, 17.5, 46, 1)
        }
    }

    Text {
        x: 6
        y: 80
        width: 272
        height: 17
        text: root.appName
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 14 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 6
        y: 105
        width: 272
        height: 13
        text: root.versionText
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.textSecondary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Bordered credits scroll well (8, 126, 268x18)
    Rectangle {
        x: 8
        y: 126
        width: 268
        height: 18
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
            clip: true

            Text {
                anchors.fill: parent
                anchors.leftMargin: 4
                anchors.rightMargin: 4
                text: root.creditsText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }

    Text {
        x: 8
        y: 152
        width: 268
        height: 80
        text: root.copyrightText
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.textSecondary
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }
}
