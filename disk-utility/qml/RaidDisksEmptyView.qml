import QtQuick
import Ambrosia

// Disk Utility RAID Assistant empty disk-list placeholder ("Click (+) to add disks"),
// pixel-matched to macOS 26 Disk Utility's SUSelectDisksPaneController.nib (446×211 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 211
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Click (+) to add disks"

    readonly property color messageInk: Theme.dark ? "#ffffff" : "#aaaaaa"

    Text {
        anchors.centerIn: parent
        text: root.message
        color: root.messageInk
        font.family: Theme.uiFont
        font.pixelSize: 22
        font.weight: Font.Bold
    }
}
