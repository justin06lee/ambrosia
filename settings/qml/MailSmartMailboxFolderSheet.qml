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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#dfdfdf" : "#232323"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"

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
        font.letterSpacing: Theme.trackingFor(13)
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
            font.letterSpacing: Theme.trackingFor(13)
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
            font.letterSpacing: Theme.trackingFor(13)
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
            font.letterSpacing: Theme.trackingFor(13)
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.folderName)
        }
    }
}
