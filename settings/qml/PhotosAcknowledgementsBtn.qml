import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Photos Acknowledgements Button — pixel-matched to IPXAboutWindow-view-158x43 (158x24pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Acknowledgements"
    signal clicked()

    width: 158
    height: 24
    implicitWidth: 158
    implicitHeight: 24
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: ackMa.pressed
            ? (root.dark ? "#4b4a4a" : "#d8d8d8")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
        }

        MouseArea {
            id: ackMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
