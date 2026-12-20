// ContactsSectionHeaderRow.qml — macOS 27.3 Contacts person list section header row
// Nib: Contacts.app/ABCleanPersonListHeaderCellView.nib (269×24 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 269
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string title: "Header Title"

    color: isDark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 12.5
        y: 6.5
        text: root.title
        color: root.isDark ? "#d9d9d9" : "#515151"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }
}
