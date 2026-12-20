// macOS 27.3 Finder iCloud Drive storage full popover banner (CloudDocsUI / Finder).
// Pixel-matched against macOS 27.3 FinderView-view-264x85 (264×85 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 264
    implicitHeight: 85
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e7e7e7" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 10
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: "There is not enough space to save\nall your documents to iCloud."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 16
        y: 49
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "You can purchase additional storage or\nremove documents from your iCloud library."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
