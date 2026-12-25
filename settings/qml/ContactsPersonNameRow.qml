// macOS 27.3 Contacts single-line person name list cell (PersonListCell.nib, 269×23 pt).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 269
    implicitHeight: 23

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string personName: "Person Name"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 1; y: 4.5
        width: parent.width - 8
        elide: Text.ElideRight
        text: root.personName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        color: root.isDark ? "#fbfbfb" : "#050505"
    }
}
