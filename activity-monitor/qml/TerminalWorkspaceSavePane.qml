import QtQuick
import Ambrosia

// Terminal.app Save Window Group accessory pane (TTWorkspaceSaveAccessory, 402x130).
// Pixel-matched against macOS 26 Terminal.app (TTWorkspaceSaveAccessory.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 402
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool restoreAllCommands: false
    property bool useAtStartup: false

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    // Restore all commands (20, 20)
    Item {
        x: 20
        y: 20
        width: 170
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.restoreAllCommands ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.restoreAllCommands
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Restore all commands"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.restoreAllCommands = !root.restoreAllCommands
        }
    }

    Text {
        x: 39
        y: 44
        width: 343
        text: "Window groups automatically restore Remote Connections and commands that are considered safe to run without confirmation. Enable this to restore all commands when opening this group."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    // Use window group when Terminal starts (20, 94)
    Item {
        x: 20
        y: 94
        width: 280
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useAtStartup ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.useAtStartup
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use window group when Terminal starts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useAtStartup = !root.useAtStartup
        }
    }
}
