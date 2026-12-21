import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Finder AirDrop Legacy Mode Popover (AirDropLegacyModePopoverView.nib, 261x119).
Item {
    id: root
    implicitWidth: 261
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool searchEnabled: true
    signal searchOlderMacRequested()

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#e5e5e5" : "#262626"
    readonly property color btnBg: searchEnabled ? (dk ? "#353333" : "#ebebeb") : (dk ? "#2d2b2b" : "#f5f5f5")
    readonly property color btnInk: searchEnabled ? (dk ? "#e5e5e5" : "#303030") : (dk ? "#6f6e6e" : "#9a9a9a")

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 12; y: 15; width: 237
        horizontalAlignment: Text.AlignHCenter
        text: "To share with someone using iOS, ask them\nto open Control Center and turn on\nAirDrop. On a Mac, ask them to go to\nAirDrop in the Finder"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        lineHeightMode: Text.FixedHeight; lineHeight: 14
        renderType: Text.QtRendering
    }

    // Search for an Older Mac button (45, 81, 171x24, r=6)
    Rectangle {
        x: 45; y: 81; width: 171; height: 24; radius: 7; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Search for an Older Mac"
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; enabled: root.searchEnabled; cursorShape: Qt.PointingHandCursor
            onClicked: root.searchOlderMacRequested()
        }
    }
}
