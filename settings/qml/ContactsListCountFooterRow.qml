// ContactsListCountFooterRow.qml — macOS 27.3 Contacts list bottom contact count footer row
// Nib: ContactsUI / CNContactListCountCellView.nib (269×70 pt)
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

    color: isDark ? "#242222" : "#ffffff"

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
