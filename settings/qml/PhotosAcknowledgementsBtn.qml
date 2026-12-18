import QtQuick
import Ambrosia

// macOS 26 Photos Acknowledgements Button — pixel-matched to IPXAboutWindow-view-158x43 (158x24pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Acknowledgements"
    signal clicked()

    width: 158
    height: 24
    implicitWidth: 158
    implicitHeight: 24
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: ackMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: ackMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
