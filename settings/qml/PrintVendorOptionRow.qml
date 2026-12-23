import QtQuick
import Ambrosia

// macOS 27.3 PrintingUI.bundle PMVendorPrintOption.nib (478x30):
// Printer vendor option row with option label and circular info (i) button.
Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30

    property bool dark: Theme.dark
    property bool matchNib: false

    property string optionTitle: matchNib ? "<Vendor Print Option>" : "Finisher Staple Mode"

    signal infoClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color infoInk: dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 6.5
        width: 424
        text: root.optionTitle
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    // Circular outline info (i) icon button (x=447.5, y=6, 17x17)
    Item {
        x: 446
        y: 4.5
        width: 20
        height: 20

        Canvas {
            anchors.fill: parent
            property color ink: root.infoInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = 10.0, cy = 10.0, r = 7.4
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.stroke()

                // Dot above 'i'
                ctx.beginPath()
                ctx.arc(cx, cy - 3.6, 0.95, 0, Math.PI * 2)
                ctx.fill()

                // Serif 'i' stem
                ctx.lineWidth = 1.35
                ctx.beginPath()
                ctx.moveTo(cx, cy - 1.2)
                ctx.lineTo(cx, cy + 4.0)
                ctx.stroke()
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(cx - 1.7, cy - 1.2)
                ctx.lineTo(cx + 0.5, cy - 1.2)
                ctx.moveTo(cx - 2.0, cy + 4.1)
                ctx.lineTo(cx + 2.0, cy + 4.1)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.infoClicked()
        }
    }
}
