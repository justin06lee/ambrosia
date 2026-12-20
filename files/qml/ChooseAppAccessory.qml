import QtQuick
import Ambrosia

// Finder Choose Application Open-panel accessory view, pixel-matched to macOS 27.3
// Finder's NavChooseApp.nib (321×89 pt).
Rectangle {
    id: root

    implicitWidth: 321
    implicitHeight: 89
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string filterLabel: "Recommended Applications"
    property bool showAlwaysOpenWith: false
    property bool alwaysOpenWith: false
    property string noteText: ""

    signal filterClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 19.5; y: 9; width: 50; height: 16
        text: "Enable:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 78.5; y: 9; width: 217; height: 24; radius: 7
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
            x: parent.width - 17.5; y: 7; width: 8; height: 10
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d")
                c.clearRect(0, 0, width, height)
                c.strokeStyle = ink
                c.lineWidth = 1.3
                c.lineCap = "round"
                c.lineJoin = "round"
                c.beginPath()
                c.moveTo(1.2, 3.6); c.lineTo(4.0, 1.0); c.lineTo(6.8, 3.6)
                c.moveTo(1.2, 6.4); c.lineTo(4.0, 9.0); c.lineTo(6.8, 6.4)
                c.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.filterClicked() }
    }

    Item {
        visible: root.showAlwaysOpenWith
        x: 94.5; y: 41; width: 140; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.alwaysOpenWith ? (root.dark ? "#4c4b4b" : "#e2e2e2") : (root.dark ? "#403f3f" : "#ebebeb")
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
        x: 98; y: 67; width: 200; height: 14
        text: root.noteText
        color: root.dark ? "#9c9c9c" : "#6c6c6c"
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
