// SafariAppLinkBanner.qml — macOS 27.3 Safari Universal App Link banner
// Nib: Safari.framework/AppLinkBanner.nib (574x54)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 574
    implicitHeight: 54
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string appName: "Maps"
    property string subtitle: "Open in Maps"

    signal openClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 52; y: 11; width: 429
        text: root.matchNib ? "App name - do not localize" : root.appName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    Text {
        x: 52; y: 29; width: 429
        text: root.matchNib ? "Open in app name - do not localize" : root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelColor
        elide: Text.ElideRight
    }

    Rectangle {
        x: 497; y: 15; width: 57; height: 24; radius: 6
        color: openMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Open"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: openMa
            anchors.fill: parent
            onClicked: root.openClicked()
        }
    }
}
