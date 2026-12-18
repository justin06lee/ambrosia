// NetworkMenuTimerHeaderRow.qml — macOS 26 Network/VPN menu bar status header row with elapsed timer
// Nib: AppleNetworkMenuHeaderView-view-300x20 (300x20)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string title: "Title"
    property string elapsedText: "0000:00:00"

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 21.5
        y: 2
        text: root.title
        color: "#929292"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: 2
        text: root.elapsedText
        color: "#929292"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
