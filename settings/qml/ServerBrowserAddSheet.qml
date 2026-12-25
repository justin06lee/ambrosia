// macOS 27.3 Server Connection Browser Add Sheet (Terminal.app/ServiceBrowser, 310x136).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 310
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string serverAddress: ""
    signal canceled()
    signal accepted(string address)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"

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
        font.variableAxes: ({ opsz: 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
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
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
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
        color: okMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.serverAddress)
        }
    }
}
