import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 489
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string folderName: ""
    signal canceled()
    signal accepted(string name)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 25
        text: "Smart Mailbox Folder:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 159.5
        y: 19
        width: 310.5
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
            text: root.folderName
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.folderName = text
            onAccepted: root.accepted(root.folderName)
        }
    }

    Rectangle {
        x: 317; y: 75; width: 70; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    Rectangle {
        x: 399; y: 75; width: 70; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.folderName)
        }
    }
}
