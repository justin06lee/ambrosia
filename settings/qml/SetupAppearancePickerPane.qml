// SetupAppearancePickerPane.qml — Setup Assistant Light, Dark and Auto appearance selector pane
// Nib: Setup Assistant.app/MBAppearanceViewController-view-630x250 (630x250)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int selectedMode: 0

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color mutedText: dark ? "#c9c9c9" : "#444444"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    MouseArea { x: 0; y: 24; width: 204; height: 160; onClicked: root.selectedMode = 0 }
    MouseArea { x: 213; y: 24; width: 204; height: 160; onClicked: root.selectedMode = 1 }
    MouseArea { x: 426; y: 24; width: 204; height: 160; onClicked: root.selectedMode = 2 }

    Text {
        x: 86.5; y: 191
        text: "Light"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 301; y: 191
        text: "Dark"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.mutedText
    }
    Text {
        x: 514; y: 191
        text: "Auto"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
}
