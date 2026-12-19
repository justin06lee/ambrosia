import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 60
    clip: true

    property bool dk: Theme.dark
    property string orderText: ""

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 117
        y: 23
        text: "Order:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 161
        y: 19
        width: 80
        height: 26
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.orderText
            onTextChanged: root.orderText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }
}
