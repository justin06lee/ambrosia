import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Photos Album Quick Actions Row — pixel-matched to IPXAlbumInfoDebugViewController-view-265x29 (265x31pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal touchDate()
    signal removePhoto()

    width: 265
    height: 31
    implicitWidth: 265
    implicitHeight: 31
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 20
        y: 5
        width: 90
        height: 20
        radius: 5
        color: touchMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Touch date"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: touchMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.touchDate()
        }
    }

    Rectangle {
        x: 150
        y: 5
        width: 90
        height: 20
        radius: 5
        color: removeMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Remove photo"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: removeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removePhoto()
        }
    }
}
