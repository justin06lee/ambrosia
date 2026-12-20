// ConsoleSaveSearchBar.qml — Console save search filter bar
// Nib: macOS 27.3 Console.app/FiltersBarSaveViewController.nib (446×94 pt)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchName: ""

    signal cancelClicked()
    signal saveClicked(string name)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 22
        text: "Save Search As:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 125; y: 17; width: 302; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchName
            onTextEdited: root.searchName = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 294.5; y: 50; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 372.5; y: 50; width: 53.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked(root.searchName) }
    }
}
