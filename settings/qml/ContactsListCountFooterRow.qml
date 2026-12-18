// ContactsListCountFooterRow.qml — macOS 26 Contacts list bottom contact count footer row
// Nib: ContactsUI / CNContactListCountCellView-view-269x70 (269x70)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 269
    implicitHeight: 70
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string countText: "Count"

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 28
        text: root.countText
        color: "#a0a0a0"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
