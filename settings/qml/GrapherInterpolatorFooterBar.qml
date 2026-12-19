import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 60
    clip: true

    property bool dk: Theme.dark

    signal strokeRequested()
    signal closeRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 274
        y: 18.5
        width: 72
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Stroke"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.strokeRequested()
        }
    }

    Rectangle {
        x: 358
        y: 18.5
        width: 72
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Close"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeRequested()
        }
    }
}
