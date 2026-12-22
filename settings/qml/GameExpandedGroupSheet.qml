import QtQuick
import Ambrosia

// Expanded multiplayer group member collection sheet (macOS 27.3 GKExpandedGroupViewController_OSX, 420x480).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Group Members"

    implicitWidth: 420
    implicitHeight: 480
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#282828" : "#f0f0f0"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 65.5
        width: 380
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Borderless collection scroll container (x=20, y=94.5, w=380, h=320)
    Rectangle {
        x: 20
        y: 94.5
        width: 380
        height: 320
        color: root.wellBg
    }
}
