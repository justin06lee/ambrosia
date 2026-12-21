import QtQuick
import Ambrosia

// Workflow Action Confirmation Panel, pixel-matched to macOS 27.3
// Automator.framework AMActionPanel.nib (463×144 pt).
Rectangle {
    id: root

    implicitWidth: 463
    implicitHeight: 144
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal cancelClicked()
    signal continueClicked()

    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        x: 300; y: 104; width: 67.5; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 375.5; y: 104; width: 67.5; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
