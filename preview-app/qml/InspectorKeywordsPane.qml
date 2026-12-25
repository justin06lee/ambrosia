import QtQuick
import Ambrosia

// Preview Inspector Keywords pane, pixel-matched to macOS 27.3
// Preview's PVInspectorPDFKeywords.nib (320×322 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 322
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var keywords: []
    property int selectedIndex: -1

    signal addClicked()
    signal removeClicked()

    readonly property color emptyInk: dark ? "#dadada" : "#3a3a3a"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segDiv: dark ? "#757474" : "#c1c1c1"

    ListView {
        x: 0; y: 0; width: root.width; height: 278
        clip: true
        model: root.keywords
        delegate: Rectangle {
            width: ListView.view.width; height: 22
            color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: modelData
                color: index === root.selectedIndex ? "#ffffff" : root.bodyInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: 400
                font.variableAxes: ({ "opsz": 12 })
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
        }
    }

    Text {
        visible: root.keywords.length === 0
        x: 0; y: 131.5; width: root.width; height: 16
        text: "No Keywords"
        color: root.emptyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 10; y: 288; width: 45; height: 24; radius: 7
        color: root.ctrlFill

        // Plus glyph (Mac 27.3 center (21.5, 299.5) pt, 10.5x10.5 pt stroke)
        Canvas {
            x: 0; y: 0; width: 22.5; height: 24
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.5, 11.5); ctx.lineTo(16.5, 11.5)
                ctx.moveTo(12.0, 7.0); ctx.lineTo(12.0, 16.0)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
        }

        Rectangle { x: 23; y: 4; width: 1; height: 16; color: root.segDiv }

        // Minus glyph (Mac 27.3 center (44.0, 299.5) pt, 10.5 pt stroke)
        Canvas {
            x: 23.5; y: 0; width: 21.5; height: 24
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 11.5); ctx.lineTo(15.5, 11.5)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
        }
    }
}
