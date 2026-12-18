// CharacterViewerCategoriesSheet.qml — macOS 26 Character Viewer Customize Categories sheet
// Nib: CharacterPalette.app/CVCustomSheet-win-340x326 (340x326)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 340
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    Text {
        x: 20; y: 21; width: 200; height: 14
        text: "Select categories:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 42; width: 300; height: 236
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    Rectangle {
        x: 172; y: 286; width: 70; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 250; y: 286; width: 70; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Done"
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
