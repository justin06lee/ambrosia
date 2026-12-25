import QtQuick
import Ambrosia 1.0

// macOS 27.3 Contacts.app PersonListHeaderCell.nib (269x21)
// Section index header row for the Contacts person list.
Item {
    id: root
    implicitWidth: 269
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headerTitle: "Header Title"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: "#5a677e"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 7
        y: 1.5
        width: parent.width - 14
        height: 16
        text: root.headerTitle
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
}
