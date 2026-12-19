import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 352
    implicitHeight: 110
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string widthValue: ""
    property string heightValue: ""
    property bool scaleBeforePadding: false
    signal dimensionsEdited(string widthText, string heightText)
    signal scaleToggled(bool value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 10
        text: "Canvas dimensions:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Text {
        x: 10
        width: 50.5
        y: 27.5
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 69.5
        y: 31
        width: 48
        height: 16
        radius: 5
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.widthValue
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.widthValue = text
                root.dimensionsEdited(root.widthValue, root.heightValue)
            }
        }
    }

    Text {
        x: 10
        width: 50.5
        y: 58.5
        horizontalAlignment: Text.AlignRight
        text: "Height:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 69.5
        y: 53
        width: 48
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.heightValue
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.heightValue = text
                root.dimensionsEdited(root.widthValue, root.heightValue)
            }
        }
    }

    Item {
        x: 10
        y: 85
        width: 240
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: root.scaleBeforePadding
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Scale image before padding"
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.scaleBeforePadding = !root.scaleBeforePadding
                root.scaleToggled(root.scaleBeforePadding)
            }
        }
    }
}
