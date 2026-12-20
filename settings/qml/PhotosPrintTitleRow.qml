// PhotosPrintTitleRow — macOS 27.3 Golden Gate IPXPrintTitleViewController-view-188x24
// Photos print layout title/caption row ("Description").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 188
    implicitHeight: 23
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string label: "Description"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0; y: 4
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
    }
}
