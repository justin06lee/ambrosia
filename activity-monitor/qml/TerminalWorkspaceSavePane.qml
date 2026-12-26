import QtQuick
import Ambrosia

// Terminal.app Save Window Group accessory pane (TTWorkspaceSaveAccessory, 402x130).
// Pixel-matched against macOS 27.3 Terminal.app (TTWorkspaceSaveAccessory.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 402
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool restoreAllCommands: false
    property bool useAtStartup: false

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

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

            Canvas {
                visible: root.restoreAllCommands
                anchors.fill: parent
                property color ink: root.checkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.reset();
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Restore all commands"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.restoreAllCommands = !root.restoreAllCommands
        }
    }

    Text {
        x: 39
        y: 44.5
        width: 348
        text: "Window groups automatically restore Remote Connections and commands that are considered safe to run without confirmation. Enable this to restore all commands when opening this group."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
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

            Canvas {
                visible: root.useAtStartup
                anchors.fill: parent
                property color ink: root.checkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.reset();
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Use window group when Terminal starts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useAtStartup = !root.useAtStartup
        }
    }
}
