import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 560
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string promptValue: ""
    property string placeholder: "Choose Songs"
    property bool allowMultiple: false
    signal promptEdited(string value)
    signal allowMultipleToggled(bool value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 14
        text: "Prompt:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 59
        y: 9
        width: 280
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Text {
            visible: promptInput.text.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholder
            color: root.dk ? "#9e9e9e" : "#767676"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: promptInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.promptValue
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.promptValue = text
                root.promptEdited(text)
            }
        }
    }

    Item {
        x: 346
        y: 14
        width: 165
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.allowMultiple
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Allow multiple selection"
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allowMultiple = !root.allowMultiple
                root.allowMultipleToggled(root.allowMultiple)
            }
        }
    }
}
