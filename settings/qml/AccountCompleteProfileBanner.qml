import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AOSUI.framework AccountProfileRemoteViewService.xpc
// AccountProfileCompleteProfileViewController.nib (659x111).
// Account profile banner pairing a 64pt leading avatar slot with 18pt name and 11pt subtitle.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string accountName: matchNib ? "Label" : "Taylor Brooks"
    property string accountEmail: matchNib ? "Label" : "taylor@ambrosia.local"

    implicitWidth: 659
    implicitHeight: 111

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 99
        y: 29
        width: root.width - 120
        height: 21
        text: root.accountName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 18
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 99
        y: 52
        width: root.width - 120
        height: 14
        text: root.accountEmail
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
