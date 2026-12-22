import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AMPDevices.framework com.apple.amp.devicesui.xpc
// AMPCapacityBarPopover.nib (77x45).
// Storage capacity segment tooltip popover displaying category name and byte total.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string categoryText: matchNib ? "XXXXXX" : "Audio"
    property string sizeText: matchNib ? "XXXXXX" : "12.4 GB"

    implicitWidth: 77
    implicitHeight: 45

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 8
        y: 5
        width: root.width - 16
        height: 16
        text: root.categoryText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 8
        y: 26
        width: root.width - 16
        height: 14
        text: root.sizeText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
