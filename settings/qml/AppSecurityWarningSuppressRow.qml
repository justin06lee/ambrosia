import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate universalAccessAuthWarn Security Warning suppress row (SecurityWarning.nib, 467x31).
Item {
    id: root
    implicitWidth: 467
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool suppressWarning: false
    signal suppressWarningToggled(bool checked)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: "#017aff"
    readonly property color tickCol: "#ffffff"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Unchecked checkbox (0, 8, 16x16, r=4.5)
    Rectangle {
        x: 0; y: 8; width: 16; height: 16; radius: 4.5
        color: root.suppressWarning ? root.cbOn : root.cbOff
        Canvas {
            id: cbC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                if (!root.suppressWarning) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.4); ctx.stroke()
            }
        }
    }

    Text {
        x: 22.5; y: 8
        text: "Do not show this warning again for this application."
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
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
