import QtQuick
import Ambrosia 1.0

// Printer supply unknown/OK status row — macOS 27.3 Golden Gate
// PrintingPrivate.framework/SupplyOK_Unkown.nib (478x24).
Item {
    id: root
    implicitWidth: 478
    implicitHeight: 24

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool embedded: false
    property string supplyName: "Black Cartridge"
    property string statusText: qsTr("OK")

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.embedded ? "transparent" : root.bgColor
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 16
        y: 4
        width: Math.max(120, root.width - 150)
        height: 16
        text: root.matchNib ? "<Supply Name>" : root.supplyName
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        anchors.right: parent.right; anchors.rightMargin: 16
        y: 4
        width: 118
        height: 16
        text: root.matchNib ? "<Status>" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
