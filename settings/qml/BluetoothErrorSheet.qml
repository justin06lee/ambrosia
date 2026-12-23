import QtQuick
import Ambrosia

// Bluetooth File Exchange error sheet, pixel-matched to macOS 27.3
// Bluetooth File Exchange.app FileTransferClientWindow.nib (420×123 pt).
Rectangle {
    id: root

    implicitWidth: 420
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string errorText: "Error"

    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Canvas {
        x: 24; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = "#3ba9ea"
            ctx.beginPath()
            ctx.roundedRect(3, 9, 58, 45, 5, 5)
            ctx.fill()
            var g = ctx.createLinearGradient(0, 16, 0, 54)
            g.addColorStop(0, "#66c8fa")
            g.addColorStop(1, "#3ba7e8")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(3, 16, 58, 38, 5, 5)
            ctx.fill()
        }
    }

    Text {
        x: 96; y: 16; width: 304; height: 16
        text: root.errorText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 328; y: 80; width: 72; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
