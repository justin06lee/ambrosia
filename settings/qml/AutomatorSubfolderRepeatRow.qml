import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string label: "Repeat for each subfolder found"
    property bool checked: false
    signal toggled(bool value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 10
        y: 11
        width: 192
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: root.checked
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}
