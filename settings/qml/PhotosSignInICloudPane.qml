import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal continueRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 240.5
        y: 20
        width: 113.5
        horizontalAlignment: Text.AlignHCenter
        text: "Sign in to iCloud"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    Text {
        x: 151.5
        y: 45
        width: 291.5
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
        x: 258
        y: 97
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.ctrlInk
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
