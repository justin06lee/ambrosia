import QtQuick
import Ambrosia

// Keychain Access Password Preview header bar, pixel-matched to macOS 27.3 Golden Gate
// Keychain Access.app PasswordPreview.nib (829×140 pt).
Rectangle {
    id: root

    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property string itemName: ""
    property string itemKind: ""
    property string itemAccount: ""
    property string itemWhere: ""
    property string itemModified: ""

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color subInk: dark ? "#b4b4b4" : "#555555"

    Text { x: 88; y: 9; width: 723; height: 16; text: root.itemName.length > 0 ? root.itemName : "Name:"; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 88; y: 29; height: 14; text: "Kind:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 122.5; y: 29; width: 688; height: 14; text: root.itemKind; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 88; y: 45; height: 14; text: "Account:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 142.5; y: 45; width: 668; height: 14; text: root.itemAccount; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 88; y: 62; height: 14; text: "Where:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 131.5; y: 62; width: 679; height: 14; text: root.itemWhere; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 88; y: 79; height: 14; text: "Modified:"; color: root.subInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 146; y: 79; width: 665; height: 14; text: root.itemModified; color: root.titleInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
}
