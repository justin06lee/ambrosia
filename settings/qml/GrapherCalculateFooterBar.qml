import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 64
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal calculateRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 319.5
        y: 20
        width: 80.5
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Calculate"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.calculateRequested()
        }
    }
}
