import QtQuick
import Ambrosia 1.0

// macOS 27.3 ContactsUI.framework CNPickerGroupHeaderCellView.nib (418x21)
// Bold group section header row for the Contacts picker list.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headerTitle: "Table View Cell"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 1.5
        y: 3.5
        width: parent.width - 2.5
        height: 15
        text: root.headerTitle
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }
}
