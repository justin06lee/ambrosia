import QtQuick
import Ambrosia

// Console Save Search sheet, pixel-matched to macOS 27.3
// Console.app FiltersBarSaveViewController.nib (446×94 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property alias searchName: nameInput.text

    signal cancelClicked()
    signal saveClicked(string name)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 22.5; width: 97.5; height: 16
        text: "Save Search As:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 124.5; y: 17; width: 302; height: 26; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Rectangle {
        x: 294; y: 50; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 372; y: 50; width: 53.5; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Save"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked(nameInput.text) }
    }
}
