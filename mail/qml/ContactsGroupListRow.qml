import QtQuick
import Ambrosia 1.0

// macOS 27.3 ContactsUI.framework CNGroupListCellView.nib (312x23)
// Contacts picker group list cell row.
Item {
    id: root
    implicitWidth: 312
    implicitHeight: 23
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
        y: 4.5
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
