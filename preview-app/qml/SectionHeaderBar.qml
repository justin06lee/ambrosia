import QtQuick
import Ambrosia

// Preview full-width collapsible section header bar, pixel-matched to macOS 26
// Preview's PVFullWidthSectionHeaderView.nib (480×29 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 29
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string title: ""
    property bool expanded: false

    signal toggled()

    readonly property color ruleColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color chevronInk: Theme.dark ? "#999999" : "#6c6c6c"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    Rectangle { x: 0; y: 0; width: root.width; height: 0.5; color: root.ruleColor }
    Rectangle { x: 0; y: root.height - 1.5; width: root.width; height: 1; color: root.ruleColor }

    Canvas {
        x: 8; y: 8; width: 13; height: 13
        rotation: root.expanded ? 90 : 0
        property color ink: root.chevronInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.5, 2.5); ctx.lineTo(8.5, 6.5); ctx.lineTo(4.5, 10.5)
            ctx.stroke()
        }
    }

    Text {
        x: 27; y: 7.5; width: root.width - 35; height: 14
        text: root.title
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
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
