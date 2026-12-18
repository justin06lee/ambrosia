// PhotosPrintTitleRow — macOS 26 IPXPrintTitleViewController-view-188x24
// Photos print layout title/caption row ("Description").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 188
    implicitHeight: 23
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string label: "Description"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0; y: 4
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }
}
