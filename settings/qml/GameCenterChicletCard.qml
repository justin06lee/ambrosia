import QtQuick
import Ambrosia 1.0

// Game Center Multiplayer Chiclet tile card — macOS 27.3 Golden Gate
// GameCenterUICore.framework/GameCenterUIService.xpc/ChicletCell_OSX.nib (162x262).
Item {
    id: root
    implicitWidth: 162
    implicitHeight: 262

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Multiline Label wraps to two lines"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 113
        width: 130
        height: 36
        text: root.matchNib ? "Multiline Label\nwraps to two lines" : root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryInk
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
}
