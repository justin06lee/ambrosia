import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 310
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property string serverAddress: ""
    signal canceled()
    signal accepted(string address)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 20
        width: 270
        text: "Enter the name or IP address of a server to\ndisplay in the server connection browser."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 19
        y: 59
        width: 272
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverAddress
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.serverAddress = text
            onAccepted: root.accepted(root.serverAddress)
        }
    }

    Rectangle {
        x: 138
        y: 92
        width: 70
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    Rectangle {
        x: 220
        y: 92
        width: 70
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.serverAddress)
        }
    }
}
