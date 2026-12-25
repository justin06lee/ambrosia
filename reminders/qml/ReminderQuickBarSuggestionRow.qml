import QtQuick
import Ambrosia

// Reminders quick-bar suggestion list cell (macOS 27.3 TTRMQuickBarSuggestionTableCellView_glass, 313x32).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Today"
    property string subtitleText: "Scheduled"

    implicitWidth: 313
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: root.dark ? "#c9c8c8" : "#404040"
    readonly property color iconInk: root.dark ? "#9c9b9b" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular ellipsis icon (x=-3, y=5, w=20, h=20)
    Canvas {
        x: -3
        y: 5
        width: 20
        height: 20
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconInk
            ctx.lineWidth = 1.4
            ctx.beginPath()
            ctx.arc(10, 10, 8.2, 0, Math.PI * 2)
            ctx.stroke()

            ctx.fillStyle = root.iconInk
            var xs = [6.3, 10.0, 13.7]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(xs[i], 10.0, 1.25, 0, Math.PI * 2)
                ctx.fill()
            }
        }
    }

    Text {
        x: 20
        y: 1.5
        width: 285
        height: 15
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "TITLE" : root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
        font.letterSpacing: -0.25
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 20
        y: 16.5
        width: 285
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "SUBTITLE" : root.subtitleText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
}
