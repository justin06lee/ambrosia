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
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: ackMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
