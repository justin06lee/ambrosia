// FontStyleReplaceSheet.qml — AppKit Font Styles duplicate style replacement confirmation sheet
// Nib: AppKit.framework/NSFontOptionsPanel.nib "Replace Style" (254×100)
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

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color labelText: dark ? "#e5e5e5" : "#222222"
    readonly property color btnText: dark ? "#e5e5e5" : "#222222"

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
