// ApfsVolumeWorkspacePane.qml — macOS 27.3 Golden Gate Disk Utility APFS volume workspace header and capacity pane
// Nib: Disk Utility.app / SUAPFSVolumeWorkspaceViewController-view-632x513 (632x513)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 632
    implicitHeight: 513
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property bool matchNib: false
    property string volumeName: "Volume Name"
    property string volumeDescription: "Basic Volume Description"
    property string systemVersion: "System Version"
    property string sharingInfo: "Sharing Info"
    property string sizeText: "Size"
    property real usedFraction: 0.0

    color: isDark ? "#242222" : "#ffffff"

    Text {
        x: 114
        y: 23.5
        text: root.volumeName
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 24 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 114.5
        y: 52
        text: root.volumeDescription
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 114.5
        y: 69.5
        text: root.systemVersion
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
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
        border.color: root.isDark ? "#9c9b9b" : "#808080"

        Rectangle {
            visible: root.usedFraction > 0
            x: 1
            y: 1
            width: Math.max(0, Math.min(parent.width - 2, (parent.width - 2) * root.usedFraction))
            height: parent.height - 2
            radius: 3
            color: "#017aff"
        }

        Text {
            visible: !root.matchNib
            anchors.centerIn: parent
            text: root.sizeText
            color: root.isDark ? "#d1d1d1" : "#3e3e3e"
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.variableAxes: ({ opsz: 18 })
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 480
        y: 74.5
        width: 120
        horizontalAlignment: Text.AlignHCenter
        text: root.sharingInfo
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 32
        y: 111.5
        width: 568
        height: 1
        color: root.isDark ? "#3f3d3d" : "#e5e5e5"
    }
}
