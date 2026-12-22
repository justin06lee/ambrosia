import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: GameCenterUI.framework GKDashboardSectionHeaderView_OSX.nib (320x31).
// Section header row inside the Game Center dashboard collection view.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: matchNib ? "Left Label" : "Achievements"

    implicitWidth: 320
    implicitHeight: 31

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 12
        width: root.width - 40
        height: 15
        text: root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
