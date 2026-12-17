import QtQuick
import Ambrosia

// Finder Choose Application Open-panel accessory view, pixel-matched to macOS 26
// Finder's NavChooseApp.nib (321×84 pt).
Rectangle {
    id: root

    implicitWidth: 321
    implicitHeight: 84
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string filterLabel: "Recommended Applications"
    property bool showAlwaysOpenWith: false
    property bool alwaysOpenWith: false
    property string noteText: ""

    signal filterClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 23.5; y: 4; width: 49; height: 16
        text: "Enable:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 78.5; y: 4; width: 217; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.filterLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.filterClicked() }
    }

    Item {
        visible: root.showAlwaysOpenWith
        x: 94.5; y: 36; width: 140; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.alwaysOpenWith ? (Theme.dark ? "#3e3e3e" : "#d4d4d4") : (Theme.dark ? "#343434" : "#dedede")
        }

        Text {
            x: 22; y: 0; height: 16
            text: "Always Open With"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysOpenWith = !root.alwaysOpenWith }
    }

    Text {
        visible: root.noteText.length > 0
        x: 98; y: 62; width: 200; height: 14
        text: root.noteText
        color: Theme.dark ? "#9c9c9c" : "#6c6c6c"
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
