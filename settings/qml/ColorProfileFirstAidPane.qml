import QtQuick
import Ambrosia

// ColorSync Profile First Aid pane, pixel-matched to macOS 26
// ColorSync Utility FirstAid.nib (600×430 pt).
Rectangle {
    id: root

    implicitWidth: 600
    implicitHeight: 430
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string logText: ""

    signal repairClicked()
    signal verifyClicked()
    signal helpClicked()

    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    // Scrollable profile verification log area (0,0 600×374)
    Rectangle {
        x: 0; y: 0; width: 600; height: 374
        color: Theme.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#353535" : "#e5e5e5"

        Text {
            x: 10; y: 8; width: 580; height: 358
            text: root.logText
            color: Theme.dark ? "#fafafa" : "#060606"
            font.family: Theme.monoFont; font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        x: 292; y: 386; width: 120; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Repair"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.repairClicked() }
    }

    Rectangle {
        x: 424; y: 386; width: 120; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Verify"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.verifyClicked() }
    }

    Rectangle {
        x: 556; y: 386; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
