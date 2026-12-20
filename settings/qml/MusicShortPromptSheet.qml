import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 360
    implicitHeight: 105
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string promptLabel: "Prompt:"
    property string valueText: ""

    signal cancelled()
    signal accepted(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 12
        text: root.promptLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 19
        y: 30
        width: 322
        height: 24
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.valueText
            onTextChanged: root.valueText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
            clip: true
            renderType: Text.QtRendering
        }
    }

    Rectangle {
        x: 182
        y: 61
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 256
        y: 61
        width: 84
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.valueText)
        }
    }
}
