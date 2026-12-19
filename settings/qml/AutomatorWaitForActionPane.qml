import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string messageText: "Perform an action, then click \"Continue\" to proceed."
    property bool stopAfterEnabled: false
    property string stopAfterMinutes: ""
    signal messageEdited(string text)
    signal stopAfterToggled(bool value)
    signal minutesEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 10
        text: "Message:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 67.5
        y: 10
        width: 316
        height: 56
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"

        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: 2.5
            anchors.bottomMargin: 4
            wrapMode: TextEdit.Wrap
            text: root.messageText
            color: root.dk ? "#ffffff" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextChanged: {
                if (text !== root.messageText) {
                    root.messageText = text
                    root.messageEdited(text)
                }
            }
        }
    }

    Item {
        x: 10
        y: 78
        width: 124
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.stopAfterEnabled
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Stop workflow after"
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.stopAfterEnabled = !root.stopAfterEnabled
                root.stopAfterToggled(root.stopAfterEnabled)
            }
        }
    }

    Rectangle {
        x: 138
        y: 73
        width: 27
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
            text: root.stopAfterMinutes
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.stopAfterMinutes = text
                root.minutesEdited(text)
            }
        }
    }

    Text {
        x: 172
        y: 78
        text: "minutes"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }
}
