// SafariNewExtensionBanner.qml — macOS 27.3 Safari New Extension Available banner
// Nib: Safari.framework/NewExtensionBanner.nib (1427x54)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 1427
    implicitHeight: 54
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string extensionName: "Extension"

    signal viewExtensionsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 239.5; y: 18.5; width: 332
        text: root.matchNib ? "New Safari Extension Available - do not localize" : "New Safari Extension Available"
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 574.5; y: 18.5; width: 422
        text: root.matchNib
              ? "Turn on \"%@\" in Safari Extensions Preferences. - do not localize"
              : "Turn on \u201C" + root.extensionName + "\u201D in Safari Extensions Settings."
        font.family: Theme.uiFont
        font.pixelSize: 14
        color: root.labelColor
    }

    Rectangle {
        x: 999; y: 15; width: 235; height: 24; radius: 6
        color: viewMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "View Extensions... - do not localize" : "View Extensions\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: viewMa
            anchors.fill: parent
            onClicked: root.viewExtensionsClicked()
        }
    }
}
