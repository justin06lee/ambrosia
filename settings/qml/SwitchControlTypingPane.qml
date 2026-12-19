import QtQuick
import Ambrosia

// macOS 26 Accessibility — Switch Control > Typing tab (412×331)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property bool showCurrentTextInKeyboardPanel: false

    signal optionToggled(bool enabled)

    implicitWidth: 412
    implicitHeight: 331
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    // Checkbox (20, 20, 16×16)
    Rectangle {
        x: 20
        y: 20
        width: 16
        height: 16
        radius: 4.5
        color: root.showCurrentTextInKeyboardPanel
            ? (root.dk ? "#0a84ff" : "#007aff")
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: typingCheckCanvas
            anchors.fill: parent
            visible: root.showCurrentTextInKeyboardPanel
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 5.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.showCurrentTextInKeyboardPanel = !root.showCurrentTextInKeyboardPanel
                root.optionToggled(root.showCurrentTextInKeyboardPanel)
            }
        }
    }

    Text {
        x: 42.5
        y: 20
        text: qsTr("Show current text in keyboard panel")
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.showCurrentTextInKeyboardPanel = !root.showCurrentTextInKeyboardPanel
                root.optionToggled(root.showCurrentTextInKeyboardPanel)
            }
        }
    }

    // Horizontal divider (20, 47.5, 372×1)
    Rectangle {
        x: 20
        y: 47.5
        width: 372
        height: 1
        color: root.dk ? "#424242" : "#eaeaea"
    }
}
