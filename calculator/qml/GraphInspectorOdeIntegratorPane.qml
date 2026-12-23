import QtQuick
import Ambrosia

// Grapher Differential Equation Integrator inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×54 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string integratorMethod: "Runge-Kutta 4th Order"
    property string stepSize: "0.1"
    signal resetRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color resetInk: dark ? "#9c9b9b" : "#7f7f7f"

    implicitWidth: 300
    implicitHeight: 54

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text { x: 18; y: 9; width: 62; height: 14; text: "Integrator:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 101; y: 6; width: 179; height: 20; radius: 6
        color: popMa.pressed ? root.popPressed : root.popFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: root.integratorMethod
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.integratorMethod = root.integratorMethod === "Runge-Kutta 4th Order" ? "Euler" : "Runge-Kutta 4th Order"
        }
    }

    Text { x: 140; y: 33; width: 58; height: 14; text: "Step Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 202; y: 28; width: 55; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.stepSize
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.stepSize = text
        }
    }

    // Compact circular refresh icon (264,28 16×22)
    Canvas {
        x: 264; y: 28; width: 16; height: 22
        property color inkCol: root.resetInk
        onInkColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = inkCol
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            var cx = 8, cy = 12.5, r = 5.5
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0.05, Math.PI * 1.5, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx - 0.8, cy - r - 2.6)
            ctx.lineTo(cx + 2.2, cy - r)
            ctx.lineTo(cx - 0.8, cy - r + 2.6)
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetRequested()
        }
    }
}
