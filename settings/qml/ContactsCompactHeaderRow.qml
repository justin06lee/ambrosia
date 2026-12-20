// ContactsCompactHeaderRow.qml — macOS 27.3 Contacts compact alphabetical list header cell
// Nib: ContactsUI / CNContactListHeaderCellView.nib (84×18 pt)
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

    color: isDark ? "#242222" : "#ffffff"

    Text {
        x: 2
        y: 0.5
        text: root.title
        color: root.isDark ? "#ffffff" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
