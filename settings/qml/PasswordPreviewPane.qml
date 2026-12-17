import QtQuick
import Ambrosia

// Keychain Password Item preview header, pixel-matched to macOS 26
// Keychain Access.app PasswordPreview.nib (829×140 pt).
Rectangle {
    id: root

    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string itemName: "Name:"
    property string itemKind: ""
    property string itemAccount: ""
    property string itemWhere: ""
    property string itemModified: ""

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color labelInk: Theme.dark ? "#a5a5a5" : "#555555"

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
