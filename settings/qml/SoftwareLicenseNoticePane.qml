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
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10; y: 317; width: 580
        horizontalAlignment: Text.AlignHCenter
        text: root.noticeText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.18
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }
}
