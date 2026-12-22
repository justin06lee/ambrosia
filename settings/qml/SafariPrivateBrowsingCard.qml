// SafariPrivateBrowsingCard.qml — macOS 27.3 Safari Start Page Private Browsing header card
// Nib: Safari.framework/StartPagePrivateBrowsingCollectionViewItem.nib (756x98)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 756
    implicitHeight: 98
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "Private Browsing"
    property string detail: "Safari keeps your browsing history private for all tabs in this window."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subLabelColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 20; y: 16; width: 716
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "Private Browsing (unlocalized)" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 20; y: 58; width: 716
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "Description first line (unlocalized)" : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.subLabelColor
    }
}
