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
    property string supplyName: "Black Cartridge"
    property string statusText: "OK"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 4
        width: 320
        height: 16
        text: root.matchNib ? "<Supply Name>" : root.supplyName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 344
        y: 4
        width: 118
        height: 16
        text: root.matchNib ? "<Status>" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
