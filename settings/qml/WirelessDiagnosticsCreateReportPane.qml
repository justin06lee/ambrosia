// macOS 26 Wireless Diagnostics create-report progress pane (WDCreateReport-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool isDark: Theme.dark
    property string statusText: "Creating diagnostics report..."
    property real progress: 0.0

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20.5
        text: "Wireless Diagnostics is gathering information about your system\nand collecting relevant files. This may take several minutes to\ncomplete."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 80.5
        text: "When finished, a diagnostics report will be created in /var/tmp."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 40
        y: 136.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 40
        y: 166
        width: 366
        height: 8
        radius: 4
        color: root.isDark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: root.isDark ? "#383838" : "#d8d8d8"

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(366, Math.round(366 * root.progress)))
            height: 8
            radius: 4
            color: root.progress > 0.0 ? "#0a84ff" : "#aaaaaa"
        }
    }
}
