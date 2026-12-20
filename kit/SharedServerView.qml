import QtQuick
import Ambrosia

// Shared macOS Shared Server connection pane for Open/Save panels, pixel-matched to macOS 27.3
// AppKit.framework NSNavSharedServerView.nib (256×189 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 256
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string serverName: ""
    property string statusText: ""

    signal connectAsClicked()
    signal shareScreenClicked()

    readonly property color boxFill: Theme.dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color btnFill: Theme.dark ? "#424141" : "#e9e9e9"
    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color mutedInk: Theme.dark ? "#8b8b8b" : "#6c6c6c"
    readonly property color btnInk: Theme.dark ? "#e6e6e5" : "#262626"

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
            renderType: Text.NativeRendering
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
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Rectangle {
            x: 76; y: 125; width: 104; height: 24; radius: 7
            color: root.btnFill
            Text {
                anchors.centerIn: parent
                text: "Connect As..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectAsClicked() }
        }

        Rectangle {
            x: 76; y: 157; width: 104; height: 24; radius: 7
            color: root.btnFill
            Text {
                anchors.centerIn: parent
                text: "Share Screen..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shareScreenClicked() }
        }
    }
}
