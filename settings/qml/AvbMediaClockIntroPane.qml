import QtQuick
import Ambrosia 1.0

// AVB Configuration media clocking assistant intro pane matched to macOS 27.3
// AVB Configuration.app/AACMediaClockIntroViewController.nib (480x165).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string introText: "The media clocking assistant walks you through re-configuring the media clocking of a connected set of ATDECC entities to be used together.\n\nThe set of possible clock domains are determined from the connections between the entities with the possible clock sources of those being presented for selection.\n\nOnce the new setup is configured a list of changes will be determined before applying them to the network."

    implicitWidth: 480
    implicitHeight: 165
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#171717" : "#ffffff"
    readonly property color wellBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color inkColor: dark ? "#ebebeb" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Rectangle {
        x: -1
        y: -1
        width: parent.width + 2
        height: parent.height + 2
        radius: 6
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder
    }

    Text {
        x: 6
        y: 4
        width: 468
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.inkColor
        wrapMode: Text.WordWrap
    }
}
