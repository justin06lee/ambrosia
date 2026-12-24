import QtQuick
import Ambrosia

// Finder Get Info Tagging Header (Finder.app/InfoWindowTaggingHeaderView.nib, 265x71).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 71
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string itemName: "Name"
    property string sizeText: "--"
    property string modifiedPrefix: "Modified:"
    property string tagsPlaceholder: "Add Tags..."

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#d2d2d2" : "#404040"
    readonly property color placeholderInk: dk ? "#c8c8c8" : "#404040"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 42x42 blue Files emblem tile (6, 6, 42x42)
    Canvas {
        x: 6
        y: 6
        width: 42
        height: 42
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 4, 0, 38)
            g.addColorStop(0.0, "#3ac4ff")
            g.addColorStop(1.0, "#0b7dff")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(4, 4, 34, 34, 8, 8)
            ctx.fill()

            // Crisp Ambrosia twin-page / folder silhouette inside
            ctx.fillStyle = "rgba(255, 255, 255, 0.92)"
            ctx.beginPath()
            ctx.roundedRect(11, 13, 20, 17, 3, 3)
            ctx.fill()
            ctx.fillStyle = "#0b7dff"
            ctx.fillRect(15, 18, 12, 2)
            ctx.fillRect(15, 22, 8, 2)
        }
    }

    Text {
        x: 49.5
        y: 9
        width: 190
        height: 16
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 220
        y: 9
        width: 39
        height: 16
        text: root.sizeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 49
        y: 28
        width: 56
        height: 14
        text: root.modifiedPrefix
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Add Tags... token well (4, 51, 257x15)
    Rectangle {
        x: 4
        y: 51
        width: 257
        height: 15
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
            clip: true

            Text {
                x: 2
                y: 0
                height: parent.height
                text: root.tagsPlaceholder
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.variableAxes: ({ "opsz": 12 })
                color: root.placeholderInk
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }

    Rectangle {
        x: 0
        y: 69.5
        width: 265
        height: 1
        color: root.ruleColor
    }
}
