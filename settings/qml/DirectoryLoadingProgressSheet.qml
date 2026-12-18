// macOS 26 Directory Utility loading progress sheet (MainWindow-win-302x105).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 302
    implicitHeight: 106

    property bool isDark: Theme.dark
    property string statusText: "Loading directory information..."
    property real progress: 0.0

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 50.5
        y: 20.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 48
        y: 62
        width: 206
        height: 8
        radius: 4
        color: root.isDark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: root.isDark ? "#383838" : "#d8d8d8"

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(206, Math.round(206 * root.progress)))
            height: 8
            radius: 4
            color: root.progress > 0.0 ? "#0a84ff" : "#aaaaaa"
        }
    }
}
