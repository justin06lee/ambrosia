// StorageCategoryPopoverCard — macOS 26 MMInfoCapacityBarPopoverView-view-94x49
// iCloud/storage capacity bar tooltip popover displaying category name and size.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 93
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string category: "Documents"
    property string sizeText: "900 MB"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12; y: 9
        text: root.category
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Text {
        x: 12; y: 26
        text: root.sizeText
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
    }
}
