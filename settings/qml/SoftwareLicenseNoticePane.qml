// macOS 26 Software License Agreement footer notice pane (LicenseContentView-view-600x350).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 600
    implicitHeight: 350

    property bool isDark: Theme.dark
    property string noticeText: "A copy of this License is saved on your system and can be found through About This Mac. It is also posted at:\nhttps://www.apple.com/legal/sla"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10; y: 318; width: 580
        horizontalAlignment: Text.AlignHCenter
        text: root.noticeText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.18
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }
}
