import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 261
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal searchOlderMacRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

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
        x: 45; y: 81; width: 171; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Search for an Older Mac"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.searchOlderMacRequested()
        }
    }
}
