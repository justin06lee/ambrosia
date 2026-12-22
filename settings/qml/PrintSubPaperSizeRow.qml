import QtQuick
import Ambrosia 1.0

// Print dialog sub-paper size menu item row — macOS 27.3 Golden Gate
// PrintingPrivate.framework/PrintingUI.bundle/PMSubPaperSizeItem.nib (221x28).
Item {
    id: root
    implicitWidth: 221
    implicitHeight: 28

    property bool dark: Theme.dark
    property bool matchNib: false
    property string paperName: "US Letter"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 36
        y: 6
        width: 173
        height: 16
        text: root.matchNib ? "<paper name>" : root.paperName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
