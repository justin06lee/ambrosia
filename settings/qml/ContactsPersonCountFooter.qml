// macOS 26 Contacts list person count footer cell (PersonCountCell-view-269x26).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 269
    implicitHeight: 26

    property bool isDark: Theme.dark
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
        color: "#a3a3a3"
        renderType: Text.QtRendering
    }
}
