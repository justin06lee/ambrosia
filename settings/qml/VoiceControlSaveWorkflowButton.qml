import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 148
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string text: "Save Workflow As..."
    signal clicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 1
        y: 1
        width: 142.5
        height: 24
        radius: 6
        color: btnArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.text
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            id: btnArea
            anchors.fill: parent
            onClicked: root.clicked()
        }
    }
}
