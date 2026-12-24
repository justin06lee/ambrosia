import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 493
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string timeRemaining: "14:59"
    property var timeOptions: ["Add More Time...", "15 Minutes", "30 Minutes", "1 Hour", "Until Tomorrow"]
    property int selectedIndex: 0
    signal addTimeSelected(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 92; y: 20
        text: "Your computer time is almost up."
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 92; y: 45; width: 382
        text: "You should finish and save your work in open programs. To request more\ntime, choose a time increment from the pop-up menu, and then ask an\nadministrator to enter an administrator name and password."
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        lineHeightMode: Text.FixedHeight; lineHeight: 14
        renderType: Text.NativeRendering
    }

    Text {
        x: 122; y: 111
        text: "Time Remaining:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 229; y: 111
        text: root.timeRemaining
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); font.features: ({ "tnum": 1 })
        renderType: Text.NativeRendering
    }

    // Add More Time... pull-down button (271, 106, 202x24, r=6)
    Rectangle {
        x: 271; y: 106; width: 202; height: 24; radius: 6; color: root.btnBg
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.timeOptions[root.selectedIndex]
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        Canvas {
            id: downChev; x: 181; y: 6; width: 14; height: 12
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 4.5); ctx.lineTo(7.0, 8.2); ctx.lineTo(10.5, 4.5); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.selectedIndex = (root.selectedIndex + 1) % root.timeOptions.length; root.addTimeSelected(root.selectedIndex) }
        }
    }

    onDarkChanged: downChev.requestPaint()
}
