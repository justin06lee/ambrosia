import QtQuick
import Ambrosia

// Disk Utility physical device workspace header pane, pixel-matched to
// macOS 27.3 Disk Utility.app's SUDeviceWorkspaceViewController.nib (632×389 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string deviceName: "Device Name"
    property string deviceDescription: "Basic Device Description"
    property string sizeText: "Size"

    implicitWidth: 632
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color titleInk: dark ? "#fbfbfb" : "#242424"
    readonly property color subInk: dark ? "#d8d8d8" : "#444444"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sizeBorder: dark ? "#9c9b9b" : "#808080"

    // 24pt Bold Device Name (112, 30)
    Text {
        x: 112; y: 30; width: 356; height: 28
        text: root.deviceName
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 13pt Basic Device Description (112, 58)
    Text {
        x: 112; y: 58; width: 356; height: 16
        text: root.deviceDescription
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 13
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

    // Full-width horizontal separator (32, 111.5, 568×1)
    Rectangle {
        x: 32; y: 111.5; width: parent.width - 64; height: 1
        color: root.sepColor
    }
}
