import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal restoreRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 20
        y: 8
        width: 128.5
        height: 20
        radius: 5
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Restore Profile Color"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.restoreRequested()
        }
    }
}
