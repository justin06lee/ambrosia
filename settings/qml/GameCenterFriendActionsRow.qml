import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 338
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    signal addFriendRequested()
    signal reportRequested()
    signal removeRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dk ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dk ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 20
        y: 8
        width: 85.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add Friend"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addFriendRequested()
        }
    }

    Rectangle {
        x: 147
        y: 8
        width: 62
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Report"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.reportRequested()
        }
    }

    Rectangle {
        x: 219
        y: 8
        width: 69
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeRequested()
        }
    }
}
