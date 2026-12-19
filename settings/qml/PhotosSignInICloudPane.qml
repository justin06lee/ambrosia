import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal continueRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 21
        width: 287
        horizontalAlignment: Text.AlignHCenter
        text: "Sign in to iCloud"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 46
        width: 287
        horizontalAlignment: Text.AlignHCenter
        text: "To use iCloud Photos you must be signed in to\nyour Apple Account in System Settings."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 104.5
        y: 97
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueRequested()
        }
    }
}
