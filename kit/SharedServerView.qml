import QtQuick
import Ambrosia

// Shared macOS Shared Server connection pane for Open/Save panels, pixel-matched to macOS 26
// AppKit.framework NSNavSharedServerView.nib (256×189 pt).
Rectangle {
    id: root

    implicitWidth: 256
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string serverName: ""
    property string statusText: ""

    signal connectAsClicked()
    signal shareScreenClicked()

    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color btnFill: Theme.dark ? "#363636" : "#dcdcdc"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: Theme.dark ? "#8b8b8b" : "#6c6c6c"
    readonly property color btnInk: Theme.dark ? "#e6e6e6" : "#222222"

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.boxFill

        Text {
            x: 16; y: 80; width: 224; height: 15
            text: root.serverName
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Text {
            x: 16; y: 103; width: 224; height: 14
            text: root.statusText
            color: root.mutedInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Rectangle {
            x: 76; y: 125; width: 104; height: 24; radius: 6
            color: root.btnFill
            Text {
                anchors.centerIn: parent
                text: "Connect As..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectAsClicked() }
        }

        Rectangle {
            x: 76; y: 157; width: 104; height: 24; radius: 6
            color: root.btnFill
            Text {
                anchors.centerIn: parent
                text: "Share Screen..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shareScreenClicked() }
        }
    }
}
