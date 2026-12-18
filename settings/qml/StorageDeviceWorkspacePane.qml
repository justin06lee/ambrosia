// StorageDeviceWorkspacePane.qml — macOS 26 Disk Utility storage device workspace header pane
// Nib: StorageUI / SUDeviceWorkspaceViewController-view-632x389 (632x389)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 632
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string deviceName: "Device Name"
    property string deviceDescription: "Basic Device Description"
    property real usedFraction: 0.0

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 114
        y: 30
        text: root.deviceName
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
    }

    Text {
        x: 114.5
        y: 59
        text: root.deviceDescription
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 13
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
        border.color: root.isDark ? "#9a9a9a" : "#7b7b7b"

        Rectangle {
            visible: root.usedFraction > 0
            x: 1
            y: 1
            width: Math.max(0, Math.min(parent.width - 2, (parent.width - 2) * root.usedFraction))
            height: parent.height - 2
            radius: 3
            color: "#007aff"
        }
    }

    Rectangle {
        x: 32
        y: 111.5
        width: 568
        height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }
}
