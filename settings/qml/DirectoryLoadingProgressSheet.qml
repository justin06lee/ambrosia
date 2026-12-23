// macOS 27.3 Directory Utility loading progress sheet (MainWindow-win-302x106).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 302
    implicitHeight: 106

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string statusText: "Loading directory information..."
    property real progress: 0.0

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 50.5
        y: 21.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 48
        y: 62
        width: 206
        height: 8
        radius: 4
        color: root.dark ? "#353333" : "#f0f0f0"
        border.width: 0.5
        border.color: root.dark ? "#3d3b3b" : "#dfdfdf"

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(206, Math.round(206 * root.progress)))
            height: 8
            radius: 4
            color: root.progress > 0.0 ? Theme.accent.bg : "#aaaaaa"
        }
    }
}
