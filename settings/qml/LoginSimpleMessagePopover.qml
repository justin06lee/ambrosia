// macOS 27.3 Golden Gate LoginUI simple two-line message popover (LUISimplePopover-view-280x61).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 280
    implicitHeight: 61

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string firstLine: "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    property string secondLine: "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 6
        width: 256
        horizontalAlignment: Text.AlignHCenter
        text: root.firstLine
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Text {
        x: 12
        y: 30
        width: 256
        horizontalAlignment: Text.AlignHCenter
        text: root.secondLine
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }
}
