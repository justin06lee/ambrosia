import QtQuick
import Ambrosia 1.0

// Expansion Slot Utility slot detail tooltip popover matched to macOS 27.3
// Expansion Slot Utility.app/ESUPopover.nib (86x24).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string tooltipText: "Slot Details"

    implicitWidth: 86
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkColor: dark ? "#ebebeb" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 3
        y: 5
        width: parent.width - 6
        height: 14
        text: root.matchNib ? "Multiline Label" : root.tooltipText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.inkColor
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }
}
