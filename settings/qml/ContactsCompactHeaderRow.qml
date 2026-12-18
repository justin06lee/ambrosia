// ContactsCompactHeaderRow.qml — macOS 26 Contacts compact alphabetical list header cell
// Nib: ContactsUI / CNContactListHeaderCellView-view-84x18 (84x18)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 84
    implicitHeight: 18
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string title: "Header Title"

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 3
        y: 0.5
        text: root.title
        color: root.isDark ? "#ffffff" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }
}
