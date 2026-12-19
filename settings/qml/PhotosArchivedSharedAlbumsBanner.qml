import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 474
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal viewRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 22
        y: 11
        text: "Archived Shared Albums"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    Text {
        x: 22
        y: 35
        width: 375
        text: "A copy of each shared album you upgraded will appear here for up to\nsix months. After that time, it will be permanently deleted."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 408.5
        y: 10
        width: 53.5
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "View"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.viewRequested()
        }
    }
}
