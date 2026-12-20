// NetworkMenuTimerHeaderRow.qml — macOS 27.3 Network/VPN menu bar status header row with elapsed timer
// Nib: AppleNetworkMenuHeaderView-view-300x20 (300x20)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "Title"
    property string elapsedText: "0000:00:00"

    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 21.5
        y: 2
        text: root.title
        color: root.dark ? "#868585" : "#8b8b8b"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: 2
        text: root.elapsedText
        color: root.dark ? "#868585" : "#8b8b8b"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
