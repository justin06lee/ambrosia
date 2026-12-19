import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 467
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property bool suppressWarning: false
    signal suppressWarningToggled(bool checked)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color tickCol: dk ? "#e1e1e1" : "#202020"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Unchecked checkbox (0, 10, 16x16, r=4.5)
    Rectangle {
        x: 0; y: 10; width: 16; height: 16; radius: 4.5
        color: root.suppressWarning ? root.cbOn : root.cbOff
        Canvas {
            id: cbC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.suppressWarning) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.4); ctx.stroke()
            }
        }
    }

    Text {
        x: 22; y: 11
        text: "Do not show this warning again for this application."
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    MouseArea {
        x: 0; y: 6; width: 340; height: 22; cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.suppressWarning = !root.suppressWarning
            cbC.requestPaint()
            root.suppressWarningToggled(root.suppressWarning)
        }
    }

    onDkChanged: cbC.requestPaint()
}
