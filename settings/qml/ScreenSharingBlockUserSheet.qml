import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 390
    implicitHeight: 112
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string emailAddress: ""
    property bool canBlock: emailAddress.length > 0

    signal cancelled()
    signal blockRequested(string email)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 28
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 116.5
        y: 23
        width: 254.5
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Text {
            visible: root.emailAddress.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "name@example.com"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#adadad" : "#8a8a8a"
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.emailAddress
            onTextChanged: root.emailAddress = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            clip: true
            renderType: Text.QtRendering
        }
    }

    Rectangle {
        x: 218
        y: 68
        width: 70
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 300
        y: 68
        width: 70
        height: 24
        radius: 6
        color: root.canBlock
               ? (root.dark ? "#353333" : "#ebebeb")
               : (root.dark ? "#2d2b2b" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: "Block"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canBlock
                   ? (root.dark ? "#e0e0e0" : "#242424")
                   : (root.dark ? "#6d6d6d" : "#c3c3c3")
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.canBlock
            cursorShape: root.canBlock ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.blockRequested(root.emailAddress)
        }
    }
}
