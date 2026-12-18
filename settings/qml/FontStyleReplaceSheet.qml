// FontStyleReplaceSheet.qml — AppKit Font Styles duplicate style replacement confirmation sheet
// Nib: AppKit.framework/NSFontOptionsPanel-win-254x94 (254x100)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 254
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal cancelClicked()
    signal replaceClicked()

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 20; width: 214
        text: "There is already a style with that name.\nDo you want to replace it?"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }

    Rectangle {
        x: 82; y: 64; width: 72; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 162; y: 64; width: 72; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Replace"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.replaceClicked() }
    }
}
