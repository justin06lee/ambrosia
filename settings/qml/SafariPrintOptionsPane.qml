import QtQuick
import Ambrosia

// Safari Print Accessory Options pane (PrintingAccessoryView, 420x78).
// Pixel-matched against macOS 27.3 Safari.framework (PrintingAccessoryView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 78
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool printBackgrounds: false
    property bool printHeadersAndFooters: false

    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"

    Item {
        x: 122.5
        y: 20
        width: 175.5
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.printBackgrounds ? Theme.accent.bg : root.checkFill
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Print backgrounds"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.printBackgrounds = !root.printBackgrounds
        }
    }

    Item {
        x: 122.5
        y: 42
        width: 185
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.printHeadersAndFooters ? Theme.accent.bg : root.checkFill
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Print headers and footers"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.printHeadersAndFooters = !root.printHeadersAndFooters
        }
    }
}
