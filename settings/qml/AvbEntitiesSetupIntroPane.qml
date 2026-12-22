import QtQuick
import Ambrosia 1.0

// AVB Configuration entities setup assistant intro pane matched to macOS 27.3
// AVB Configuration.app/AACEntitiesSetupIntroViewController.nib (480x168).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string introText: "The entities setup assistant walks you through configuring a set of ATDECC entities to be used together.\n\nAfter selecting a network interface, an AVB domain and a set of the available AVB entities, the settings are enumerated and compatible options are presented. Stream connections are also enumerated with possible sources to choose from.\n\nOnce the new setup is configured, a list of changes will be determined before applying them to the network."

    implicitWidth: 480
    implicitHeight: 168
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
