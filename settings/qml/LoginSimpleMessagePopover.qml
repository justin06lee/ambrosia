// macOS 26 LoginUI simple two-line message popover (LUISimplePopover-view-280x61).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 280
    implicitHeight: 61

    property bool isDark: Theme.dark
    property string firstLine: "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    property string secondLine: "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 6.5
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.firstLine
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Normal
        font.letterSpacing: -0.3
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 30.5
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.secondLine
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Normal
        font.letterSpacing: -0.3
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
