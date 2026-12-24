import QtQuick
import Ambrosia

// Network Volume Password Sheet (NetAuthAgent.app/VolumePassword.nib, 420x144).
// Pixel-matched against macOS 27.3 Golden Gate NetAuthAgent.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 420
    implicitHeight: 144
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string promptText: "<< from Localizable.strings >>"
    property string passwordText: ""

    signal cancelled()
    signal accepted(string password)

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia glass network-globe cube emblem (64x64 at x=20, y=20)
    Canvas {
        id: netCubeEmblem
        x: 20
        y: 20
        width: 64
        height: 64
        property bool dark: root.dk
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            // Outer translucent glass cube housing
            var cubeGrad = ctx.createLinearGradient(0, 6, 0, 56)
            cubeGrad.addColorStop(0, "#4c515c")
            cubeGrad.addColorStop(0.5, "#2b2f38")
            cubeGrad.addColorStop(1, "#1e2229")
            ctx.fillStyle = cubeGrad
            ctx.beginPath()
            ctx.roundedRect(9, 7, 46, 48, 5, 5)
            ctx.fill()
            ctx.strokeStyle = "rgba(255,255,255,0.35)"
            ctx.lineWidth = 1
            ctx.stroke()

            // Glowing indigo-silver network sphere inside
            var orbGrad = ctx.createRadialGradient(28, 26, 3, 32, 32, 20)
            orbGrad.addColorStop(0, "#eef5ff")
            orbGrad.addColorStop(0.45, "#9bb3db")
            orbGrad.addColorStop(1, "#4e5e87")
            ctx.fillStyle = orbGrad
            ctx.beginPath()
            ctx.arc(32, 32, 19, 0, Math.PI * 2)
            ctx.fill()

            // Constellation arcs & nodes
            ctx.strokeStyle = "rgba(255,255,255,0.65)"
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(18, 28); ctx.quadraticCurveTo(32, 22, 46, 29)
            ctx.moveTo(22, 42); ctx.quadraticCurveTo(33, 33, 44, 21)
            ctx.moveTo(24, 19); ctx.quadraticCurveTo(32, 34, 41, 45)
            ctx.stroke()

            ctx.fillStyle = "#ffffff"
            var pts = [[24, 25], [37, 24], [30, 34], [42, 37], [22, 38]]
            for (var i = 0; i < pts.length; i++) {
                ctx.beginPath()
                ctx.arc(pts[i][0], pts[i][1], 1.8, 0, Math.PI * 2)
                ctx.fill()
            }
            ctx.restore()
        }
    }

    Text {
        x: 92
        y: 20
        width: 308
        height: 16
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 60
        width: 64
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 161
        y: 55
        width: 240
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.textPrimary
            clip: true
            onTextEdited: root.passwordText = text
            onAccepted: root.accepted(root.passwordText)
        }
    }

    Rectangle {
        x: 256
        y: 100
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 334
        y: 100
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.passwordText)
        }
    }
}
