// macOS 27.3 Software License Agreement footer notice pane (Setup Assistant.app/LicenseContentView, 600x350).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 600
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string noticeText: "A copy of this License is saved on your system and can be found through About This Mac. It is also posted at:\nhttps://www.apple.com/legal/sla"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10; y: 317; width: 580
        horizontalAlignment: Text.AlignHCenter
        text: root.noticeText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
