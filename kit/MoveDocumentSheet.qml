import QtQuick
import Ambrosia

// Shared macOS Move Document sheet, pixel-matched to macOS 27.3
// AppKit.framework NSMovePanelContentView.nib (320×92 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string destinationLabel: "Documents"

    signal destinationClicked()
    signal cancelClicked()
    signal moveClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.moveClicked()
    Keys.onEnterPressed: root.moveClicked()

    Text {
        x: 18; y: 24; width: 57; height: 16
        text: "Move To:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 83; y: 20; width: 217; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.destinationLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.destinationClicked() }
    }

    Rectangle {
        x: 150; y: 52; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 228; y: 52; width: 72; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        Text {
            anchors.centerIn: parent
            text: "Move"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.moveClicked() }
    }
}
