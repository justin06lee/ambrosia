import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal manageRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 293
        y: 0
        width: 137
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Manage Apple ID…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.manageRequested()
        }
    }
}
