// macOS 26 Wireless Diagnostics running-tests progress pane (WDDiagnose-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool isDark: Theme.dark
    property string statusText: "Analyzing wireless environment..."
    property real progress: 0.0

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20.5
        text: "Wireless Diagnostics is running diagnostics tests. This may take\nseveral minutes to complete."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 38
        y: 145.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 38
        y: 175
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
