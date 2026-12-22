import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: FamilyCircleUI.framework FASharingTransportItem.nib (83x68).
// Family Sharing transport option tile with 32pt centered icon slot and bottom caption.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string transportLabel: matchNib ? "Label" : "Messages"

    implicitWidth: 83
    implicitHeight: 68

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 2
        y: 41
        width: root.width - 4
        height: 16
        text: root.transportLabel
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
