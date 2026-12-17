import QtQuick
import Ambrosia

// Directory Utility Add Directory Domains sheet, pixel-matched to macOS 26
// Directory Utility.app AddNodes.nib (482×369 pt).
Rectangle {
    id: root

    implicitWidth: 482
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var domains: []

    signal cancelClicked()
    signal addClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#292929" : "#f4f5f5"

    // Available Directory Domains table (20,20 442×285)
    Rectangle {
        x: 20; y: 20; width: 442; height: 285
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 18pt row stripes clipped strictly inside 1pt border
        Item {
            x: 1; y: 29; width: 440; height: 255; clip: true
            Column {
                width: 440
                Repeater {
                    model: 15
                    Rectangle { width: 440; height: 18; color: index % 2 === 0 ? root.rowEven : root.rowOdd }
                }
            }
        }

        // Header bar (28pt tall inside border)
        Rectangle {
            x: 1; y: 1; width: 440; height: 27; color: root.headerBg
            Text {
                x: 10; y: 0; height: 27; text: "Available Directory Domains"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
        Rectangle { x: 1; y: 28; width: 440; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 440; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    Rectangle {
        x: 306; y: 325; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 390; y: 325; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Add"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
}
