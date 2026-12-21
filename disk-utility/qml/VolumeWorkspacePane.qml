import QtQuick
import Ambrosia

// Disk Utility volume workspace header pane, pixel-matched to macOS 27.3
// Disk Utility.app's SUVolumeWorkspaceViewController.nib (632×389 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string volumeName: "Volume Name"
    property string volumeDescription: "Basic Volume Description"
    property string systemVersion: "System Version"
    property string sizeText: "Size"
    property string sharingInfo: "Sharing Info"

    implicitWidth: 632
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color titleInk: dark ? "#fbfbfb" : "#242424"
    readonly property color subInk: dark ? "#d8d8d8" : "#444444"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sizeBorder: dark ? "#9c9b9b" : "#808080"

    // 24pt Bold Volume Name (112, 23)
    Text {
        x: 112; y: 23; width: 352; height: 28
        text: root.volumeName
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 13pt Basic Volume Description (112, 51)
    Text {
        x: 112; y: 51; width: 352; height: 16
        text: root.volumeDescription
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 11pt System Version (112, 69)
    Text {
        x: 112; y: 69; width: 352; height: 14
        text: root.systemVersion
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Size bordered badge (480, 34.5, 120×39, r=4)
    Rectangle {
        x: 480; y: 34.5; width: 120; height: 39; radius: 4
        color: "transparent"
        border.width: 1
        border.color: root.sizeBorder
        Text {
            anchors.centerIn: parent
            text: root.sizeText
            color: root.subInk
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.weight: Font.Light
            renderType: Text.NativeRendering
        }
    }

    // 9pt Sharing Info centered beneath Size box (480, 75.5, 120×11)
    Text {
        x: 480; y: 75.5; width: 120; height: 11
        text: root.sharingInfo
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 9
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Full-width horizontal separator (32, 111.5, 568×1)
    Rectangle {
        x: 32; y: 111.5; width: parent.width - 64; height: 1
        color: root.sepColor
    }
}
