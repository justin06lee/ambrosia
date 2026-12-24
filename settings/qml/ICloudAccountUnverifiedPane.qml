import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 428
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal resendRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20.5
        text: "Account Not Verified"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 41.5
        text: "Check your email for instructions for verifying your account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 137.5
        y: 63
        width: 153
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Resend Verification Email"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resendRequested()
        }
    }
}
