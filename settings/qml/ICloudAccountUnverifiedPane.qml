import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 428
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    signal resendRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color btnFill: dk ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dk ? "#dfdfdf" : "#232323"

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
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 41.5
        text: "Check your email for instructions for verifying your account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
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
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resendRequested()
        }
    }
}
