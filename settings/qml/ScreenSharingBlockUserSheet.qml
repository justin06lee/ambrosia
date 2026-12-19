import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 390
    implicitHeight: 100
    clip: true

    property bool dk: Theme.dark
    property string emailAddress: ""
    property bool canBlock: emailAddress.length > 0

    signal cancelled()
    signal blockRequested(string email)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 28
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 116.5
        y: 23
        width: 254.5
        height: 26
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Text {
            visible: root.emailAddress.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "name@example.com"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#7f7f7f" : "#767676"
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
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }

    Rectangle {
        x: 218
        y: 56
        width: 70
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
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
        y: 56
        width: 70
        height: 24
        radius: 6
        color: root.canBlock
               ? (root.dk ? "#303030" : "#e3e3e3")
               : (root.dk ? "#262626" : "#ececec")

        Text {
            anchors.centerIn: parent
            text: "Block"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canBlock
                   ? (root.dk ? "#e6e6e6" : "#1f1f1f")
                   : (root.dk ? "#636363" : "#9c9c9c")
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
