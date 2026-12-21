import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 431
    implicitHeight: 188
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string passcode: ""
    signal canceled()
    signal connectRequested(string passcode)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnInk: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 20.5
        text: "Provide a passcode to use when connecting to this device"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Text {
        x: 31
        y: 44.5
        width: 376
        text: "A passcode is needed to complete a connection between this computer\nand your device. Check the documentation that came with your device\nfor the proper passcode to use with your device."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 133
        y: 99
        width: 168
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.passcode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.QtRendering
            onTextEdited: root.passcode = text
            onAccepted: root.connectRequested(root.passcode)
        }
    }

    Rectangle {
        x: 223
        y: 144
        width: 90
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    Rectangle {
        x: 325
        y: 144
        width: 86
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Connect"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.connectRequested(root.passcode)
        }
    }
}
