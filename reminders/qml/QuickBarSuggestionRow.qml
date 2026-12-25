import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate RemindersUICore.framework/TTRMQuickBarSuggestionTableCellView.nib (313x32).
Item {
    id: root
    implicitWidth: 313
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "TITLE"
    property string subtitleText: "SUBTITLE"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#c9c8c8" : "#404040"
    readonly property color glyphColor: dark ? "#9c9b9b" : "#808080"

    onDarkChanged: iconCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia circular ellipsis glyph aligned to nib's left icon slot.
    Canvas {
        id: iconCanvas
        x: -2; y: 6; width: 18; height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.glyphColor
            ctx.fillStyle = root.glyphColor
            ctx.lineWidth = 1.25
            ctx.beginPath()
            ctx.arc(9, 9, 7.25, 0, Math.PI * 2)
            ctx.stroke()
            var xs = [5.4, 9.0, 12.6]
            for (var i = 0; i < xs.length; i++) {
                ctx.beginPath()
                ctx.arc(xs[i], 9, 1.15, 0, Math.PI * 2)
                ctx.fill()
            }
        }
    }

    Text {
        x: 20; y: 1.5; width: 290; height: 15
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
        font.letterSpacing: -0.25
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 20; y: 16.5; width: 290; height: 14
        text: root.subtitleText
        color: root.inkSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
}
