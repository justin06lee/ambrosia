// AvbChangeRequestUnsatisfiableSheet.qml — macOS 26 AVB Unsatisfiable Change Request dialog
// Nib: AVB Audio Configuration.app/AACChangeRequestUnsatisfiableWindowController-win-480x148 (480x148)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool ignoreUnsatisfiable: false
    signal ignoreRequestClicked()

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"

    // Left icon bezel (74x74 at x: 18, y: 18)
    Canvas {
        id: avbBezel
        x: 18; y: 18; width: 74; height: 74
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var rim = Theme.dark ? "#666666" : "#ffffff"
            var capFill = Theme.dark ? "#272727" : "#ececec"

            ctx.fillStyle = capFill
            ctx.beginPath()
            ctx.moveTo(2, 8.5); ctx.lineTo(2, 5); ctx.quadraticCurveTo(2, 2, 5, 2)
            ctx.lineTo(69, 2); ctx.quadraticCurveTo(72, 2, 72, 5); ctx.lineTo(72, 8.5)
            ctx.closePath(); ctx.fill()

            ctx.beginPath()
            ctx.moveTo(2, 65.5); ctx.lineTo(2, 69); ctx.quadraticCurveTo(2, 72, 5, 72)
            ctx.lineTo(69, 72); ctx.quadraticCurveTo(72, 72, 72, 69); ctx.lineTo(72, 65.5)
            ctx.closePath(); ctx.fill()

            ctx.strokeStyle = rim
            ctx.lineWidth = 2.0; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(1, 7.5); ctx.lineTo(1, 5.5); ctx.quadraticCurveTo(1, 1, 5.5, 1)
            ctx.lineTo(68.5, 1); ctx.quadraticCurveTo(73, 1, 73, 5.5); ctx.lineTo(73, 7.5)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(1, 66.5); ctx.lineTo(1, 68.5); ctx.quadraticCurveTo(1, 73, 5.5, 73)
            ctx.lineTo(68.5, 73); ctx.quadraticCurveTo(73, 73, 73, 68.5); ctx.lineTo(73, 66.5)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { avbBezel.requestPaint() } }
    }

    Rectangle {
        x: 98; y: 68; width: 16; height: 16; radius: 4.5
        color: root.ignoreUnsatisfiable ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: ignChk
            anchors.fill: parent
            visible: root.ignoreUnsatisfiable
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { ignChk.requestPaint() } }
        }
    }
    Text {
        x: 120; y: 68; height: 16
        text: "Ignore unsatisfiable requests"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 96; y: 66; width: 230; height: 20
        onClicked: { root.ignoreUnsatisfiable = !root.ignoreUnsatisfiable; ignChk.requestPaint() }
    }

    Rectangle {
        x: 347.5; y: 104; width: 112.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Ignore request"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.ignoreRequestClicked() }
    }
}
