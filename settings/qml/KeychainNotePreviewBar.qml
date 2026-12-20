import QtQuick
import Ambrosia

// Keychain Access Secure Note Preview header bar, pixel-matched to macOS 27.3 Golden Gate
// Keychain Access.app NotePreview.nib (829×140 pt).
Rectangle {
    id: root

    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string itemName: ""
    property string itemKind: ""
    property string itemModified: ""

    readonly property color titleInk: dark ? "#e5e5e5" : "#242424"
    readonly property color subInk: dark ? "#d5d5d5" : "#424242"

    Text { x: 88; y: 9; width: 723; height: 16; text: root.itemName.length > 0 ? root.itemName : "Name:"; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 88; y: 29; height: 14; text: "Kind:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 123.5; y: 29; width: 687; height: 14; text: root.itemKind; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 87; y: 45; height: 14; text: "Modified:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 146; y: 45; width: 665; height: 14; text: root.itemModified; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
