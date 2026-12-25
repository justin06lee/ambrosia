import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 233
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property var commands: ["Start slideshow", "Stop slideshow", "Next slide", "Previous slide", "Pause slideshow", "Resume slideshow"]
    property int commandIndex: 0
    signal commandSelected(int index)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color btnInk: dk ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dk ? "#353333" : "#ebebeb"
    readonly property color chevCol: dk ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 12
        text: "Command:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Command popup (75.5, 9, 146.5x20, r=5)
    Rectangle {
        x: 75.5; y: 9; width: 146.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.commands[root.commandIndex]
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        Canvas {
            id: cmdChev; x: 128; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.commandIndex = (root.commandIndex + 1) % root.commands.length; root.commandSelected(root.commandIndex) }
        }
    }

    onDkChanged: cmdChev.requestPaint()
}
