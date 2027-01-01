// StorageCategoryPopoverCard — macOS 27.3 MMInfoCapacityBarPopoverView-view-94x48
// iCloud/storage capacity bar tooltip popover displaying category name and size.
import QtQuick
import Ambrosia

Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 94
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string category: "Documents"
    property string sizeText: "900 MB"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 12.5; y: 8.5
        text: root.category
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 12.5; y: 26
        text: root.sizeText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#d2d2d2" : "#404040"
    }
}
