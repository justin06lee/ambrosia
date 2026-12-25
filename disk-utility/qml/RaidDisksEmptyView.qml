import QtQuick
import Ambrosia

// Disk Utility RAID Assistant empty disk-list placeholder ("Click (+) to add disks"),
// pixel-matched to macOS 27.3 Disk Utility's SUSelectDisksPaneController.nib (446×211 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 446
    implicitHeight: 211
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: "Click (+) to add disks"

    readonly property color messageInk: dark ? "#fefefe" : "#aaaaaa"

    Text {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -0.5
        anchors.verticalCenterOffset: -1.25
        text: root.message
        color: root.messageInk
        font.family: Theme.uiFont
        font.pixelSize: 22
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 22 })
        renderType: Text.NativeRendering
    }
}
