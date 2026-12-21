import QtQuick
import Ambrosia

// ColorSync Profile First Aid pane, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility FirstAid.nib (600×430 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 600
    implicitHeight: 430
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string logText: ""

    signal repairClicked()
    signal verifyClicked()
    signal helpClicked()

    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Scrollable profile verification log area (0,0 600×374)
    Rectangle {
        x: 0; y: 0; width: 600; height: 374
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Text {
            x: 10; y: 8; width: 580; height: 358
            text: root.logText
            color: root.dark ? "#e5e5e5" : "#262626"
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
