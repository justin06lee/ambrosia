import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: ConfigurationProfilesUI.framework CPUI_Progress_MessageOnly.nib (480x56).
// Centered progress status message banner displayed while installing or verifying profiles.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string messageText: matchNib ? "<Do not localize>" : "Verifying configuration profile…"

    implicitWidth: 480
    implicitHeight: 56

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 18
        y: 20
        width: root.width - 36
        height: 16
        text: root.messageText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
