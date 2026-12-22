import QtQuick
import Ambrosia 1.0

// macOS 27.3 AddressBook.framework TextAttributeView.nib (447x16)
// Two-column contact card attribute key/value row.
Item {
    id: root
    implicitWidth: 447
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string labelText: "Label"
    property string valueText: "Value"
    property color valueColor: "#000000"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#a6a6a6" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 4
        y: 0
        width: 106
        height: 16
        text: root.labelText
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 112
        y: 0
        width: 318
        height: 16
        text: root.valueText
        color: root.valueColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
}
