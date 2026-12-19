import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    signal manageRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dk ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dk ? "#dfdfdf" : "#232323"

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
            text: "Manage Apple ID..."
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
