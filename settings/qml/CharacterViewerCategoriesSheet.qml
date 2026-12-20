// CharacterViewerCategoriesSheet.qml — macOS 27.3 Character Viewer Customize Categories sheet
// Nib: CharacterPalette.app/CVCustomSheet-win-340x326 (340x326)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 340
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"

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
