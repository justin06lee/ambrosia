import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 390
    implicitHeight: 100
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
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 28
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 116.5
        y: 23
        width: 254.5
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            visible: root.emailAddress.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "name@example.com"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#adadad" : "#8a8a8a"
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        x: 218
        y: 56
        width: 70
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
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
               ? (root.dark ? "#303030" : "#e3e3e3")
               : (root.dark ? "#282828" : "#ededed")

        Text {
            anchors.centerIn: parent
            text: "Block"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.canBlock
                   ? (root.dark ? "#e0e0e0" : "#242424")
                   : (root.dark ? "#6d6d6d" : "#b8b8b8")
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.canBlock
            cursorShape: root.canBlock ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.blockRequested(root.emailAddress)
        }
    }
}
