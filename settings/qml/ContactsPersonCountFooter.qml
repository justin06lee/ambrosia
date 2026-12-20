// macOS 27.3 Contacts list person count footer cell (PersonCountCell.nib, 269×26 pt).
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
        color: root.isDark ? "#242222" : "#ffffff"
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
