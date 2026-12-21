// StorageVolumeWorkspacePane.qml — macOS 27.3 Disk Utility compact volume workspace header pane
// Nib: StorageUI / SUVolumeWorkspaceViewController-view-632x389 (632x389)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 632
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string volumeName: "Volume Name"
    property string volumeDescription: "Basic Volume Description"
    property string systemVersion: "System Version"
    property string sizeText: "Size"
    property string sharingInfo: "Sharing Info"
    property real usedFraction: 0.0

    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 114
        y: 23.5
        text: root.volumeName
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
    }

    Text {
        x: 114.5
        y: 52
        text: root.volumeDescription
        color: root.dark ? "#d2d2d2" : "#404040"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 114.5
        y: 69.5
        text: root.systemVersion
        color: root.dark ? "#d2d2d2" : "#404040"
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        id: usageBox
        x: 480
        y: 34.5
        width: 120
        height: 39
        radius: 4
        color: "transparent"
        border.width: 1
        border.color: root.dark ? "#9c9b9b" : "#808080"

        Rectangle {
            visible: root.usedFraction > 0
            x: 1
            y: 1
            width: Math.max(0, Math.min(parent.width - 2, (parent.width - 2) * root.usedFraction))
            height: parent.height - 2
            radius: 3
            color: "#007aff"
        }

        Text {
            anchors.centerIn: parent
            text: root.sizeText
            color: root.dark ? "#d2d2d2" : "#404040"
            font.family: Theme.uiFont
            font.pixelSize: 18
        }
    }

    Text {
        x: 480
        y: 76
        width: 120
        horizontalAlignment: Text.AlignHCenter
        text: root.sharingInfo
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 10
    }

    Rectangle {
        x: 32
        y: 111.5
        width: 568
        height: 1
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }
}
