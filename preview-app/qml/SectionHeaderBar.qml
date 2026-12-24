import QtQuick
import Ambrosia

// Preview full-width collapsible section header bar, pixel-matched to macOS 27.3
// Preview's PVFullWidthSectionHeaderView.nib (480×29 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 480
    implicitHeight: 29
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: ""
    property bool expanded: false

    signal toggled()

    readonly property color ruleColor: dark ? "#474646" : "#eaeaea"
    readonly property color chevronInk: dark ? "#808080" : "#bfbfbf"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Rectangle { x: 0; y: 0; width: root.width; height: 0.5; color: root.ruleColor }
    Rectangle { x: 0; y: root.height - 1.5; width: root.width; height: 1; color: root.ruleColor }

    Canvas {
        x: 8; y: 8; width: 13; height: 13
        rotation: root.expanded ? 90 : 0
        property color ink: root.chevronInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.7
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.5, 2.5); ctx.lineTo(8.5, 6.5); ctx.lineTo(4.5, 10.5)
            ctx.stroke()
        }
    }

    Text {
        x: 29.5; y: 7.5; width: root.width - 37.5; height: 14
        text: root.title
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.expanded = !root.expanded
            root.toggled()
        }
    }
}
