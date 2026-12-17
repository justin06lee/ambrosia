import QtQuick
import Ambrosia

// Console Save Search sheet, pixel-matched to macOS 26
// Console.app FiltersBarSaveViewController.nib (446×94 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias searchName: nameInput.text

    signal cancelClicked()
    signal saveClicked(string name)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 20; y: 22; width: 97.5; height: 16
        text: "Save Search As:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 124.5; y: 17; width: 302; height: 26; radius: 6
        color: Theme.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#333333" : "#d1d1d1"
        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
        }
    }

    Rectangle {
        x: 294; y: 50; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 372; y: 50; width: 53.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Save"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked(nameInput.text) }
    }
}
