import QtQuick
import Ambrosia

// Disk Utility RAID Assistant "Select Disks" pane, pixel-matched to
// macOS 26 Disk Utility's SUSelectDisksPaneController.nib (486×321 pt).
Rectangle {
    id: root

    implicitWidth: 486
    implicitHeight: 321
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string raidType: "<type>"
    property string introText: "Add the disks you would like to include in this " + raidType
        + ". Only the disks that meet the requirements for the set are displayed. You can connect external disks at this time."
    property alias boxContent: boxArea.data

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color boxBorder: Theme.dark ? "#1a1a1a" : "#e6e6e6"

    Text {
        x: 20; y: 20; width: 424; height: 48
        text: root.introText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // NSBox container (x=20, y=76, w=446, h=225, 1 pt border, white custom fill)
    Rectangle {
        x: 20; y: 76; width: root.width - 40; height: root.height - 96
        color: "#ffffff"
        border.width: 1
        border.color: root.boxBorder

        Item {
            id: boxArea
            anchors.fill: parent
            anchors.margins: 1
            clip: true
        }
    }
}
