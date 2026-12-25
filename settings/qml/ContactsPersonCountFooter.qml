// macOS 27.3 Contacts list person count footer cell (PersonCountCell.nib, 269×26 pt).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 269
    implicitHeight: 26

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string countText: "Person Count"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5.5
        text: root.countText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        font.weight: Font.Medium
        color: "#a3a3a3"
    }
}
