import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 51
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal manageRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color secondaryInk: "#939393"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20.5
        y: 6.5
        text: "iCloud"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleInk
        renderType: Text.QtRendering
    }

    Text {
        x: 387.5 - implicitWidth
        y: 7.5
        text: "iCloud Storage:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 397
        y: 2
        width: 83
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Manage…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.manageRequested()
        }
    }
}
