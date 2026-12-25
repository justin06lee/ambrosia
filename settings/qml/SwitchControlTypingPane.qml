import QtQuick
import Ambrosia

// macOS 27.3 Accessibility — Switch Control > Typing tab (412×331)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool showCurrentTextInKeyboardPanel: false

    signal optionToggled(bool enabled)

    implicitWidth: 412
    implicitHeight: 331
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    // Checkbox (20, 20, 16×16)
    Rectangle {
        x: 20
        y: 20
        width: 16
        height: 16
        radius: 4.5
        color: root.showCurrentTextInKeyboardPanel
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: typingCheckCanvas
            anchors.fill: parent
            visible: root.showCurrentTextInKeyboardPanel
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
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
        color: root.dark ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering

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
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }
}
