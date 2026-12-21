import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 148
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string text: "Save Workflow As..."
    signal clicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 1
        y: 1
        width: 142.5
        height: 24
        radius: 6
        color: btnArea.pressed
               ? (root.dk ? "#434141" : "#dcdcdc")
               : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.text
            color: root.dk ? "#e0e0e0" : "#242424"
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
