import QtQuick
import Ambrosia

// Keychain Password Item preview header, pixel-matched to macOS 27.3 Golden Gate
// Keychain Access.app PasswordPreview.nib (829×140 pt).
Rectangle {
    id: root

    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string itemName: "Name:"
    property string itemKind: ""
    property string itemAccount: ""
    property string itemWhere: ""
    property string itemModified: ""

    readonly property color titleInk: root.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: root.dark ? "#a5a5a5" : "#555555"

    Text { x: 90; y: 9; width: 719; height: 16; text: root.itemName; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

    Text { x: 90; y: 29; height: 14; text: "Kind:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 124.5; y: 29; width: 684.5; height: 14; text: root.itemKind; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

    Text { x: 90; y: 45; height: 14; text: "Account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 144.5; y: 45; width: 664.5; height: 14; text: root.itemAccount; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

    Text { x: 90; y: 62; height: 14; text: "Where:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 133.5; y: 62; width: 675.5; height: 14; text: root.itemWhere; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

    Text { x: 90; y: 79; height: 14; text: "Modified:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 148; y: 79; width: 661; height: 14; text: root.itemModified; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
}
