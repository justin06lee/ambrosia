import QtQuick
import Ambrosia 1.0

// macOS 27.3 AddressBook.framework ABCleanGroupEntryListCellView.nib (100x22)
// Editable group entry list cell row for the Contacts sidebar.
Item {
    id: root
    implicitWidth: 100
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string groupName: "Table View Cell"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 3.5
        width: parent.width
        height: 16
        text: root.groupName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
}
