import QtQuick
import Ambrosia

// AppKit HDR Color Panel (AppKit.framework/NSColorPanel.nib, 454x490).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 454
    implicitHeight: 490
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string hdrBoostText: "100%"
    property string opacityText: "100%"
    property color currentColor: "#ffffff"

    signal eyedropperClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textDisabled: dk ? "#737373" : "#9c9c9c"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color hdrTrackFilled: dk ? "#474646" : "#d5d5d5"
    readonly property color hdrTrackUnfilled: dk ? "#393838" : "#e6e6e6"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color swatchBorder: dk ? "#5a5959" : "#bdbdbd"
    readonly property color eyedropperInk: dk ? "#909090" : "#707070"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // HDR Boost row
    Text {
        x: 20
        y: 276
        width: 80
        height: 14
        text: "HDR Boost"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // HDR Boost slider track (20, 300, 356x4)
    Rectangle {
        x: 20
        y: 300
        width: 356
        height: 4
        radius: 2
        color: root.hdrTrackUnfilled
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: 178
            height: 4
            radius: 2
            color: root.hdrTrackFilled
        }
    }

    // End tick dots under HDR Boost track
    Rectangle { x: 24; y: 307; width: 1.5; height: 1.5; radius: 0.75; color: root.hdrTrackFilled }
    Rectangle { x: 370.5; y: 307; width: 1.5; height: 1.5; radius: 0.75; color: root.hdrTrackFilled }

    // HDR Boost white pill knob (193, 293, 10x18)
    Rectangle {
        x: 193
        y: 293
        width: 10
        height: 18
        radius: 5
        color: "#ffffff"
        border.width: root.dk ? 0 : 0.5
        border.color: "#e2e2e2"
    }

    // HDR Boost disabled field (384, 291, 50x22)
    Rectangle {
        x: 383
        y: 290
        width: 52
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            Text {
                anchors.centerIn: parent
                text: root.hdrBoostText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textDisabled
                renderType: Text.NativeRendering
            }
        }
    }

    // Opacity row
    Text {
        x: 20
        y: 322
        width: 60
        height: 14
        text: "Opacity"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Opacity checkerboard capsule slider (20, 337, 356x22)
    Canvas {
        x: 20
        y: 337
        width: 356
        height: 22
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 10.5, 10.5)
            ctx.clip()

            var lightSq = isDark ? "#ffffff" : "#e5e5e5"
            var darkSq = isDark ? "#333333" : "#ffffff"
            var tile = 7.5
            for (var r = 0; r < 4; r++) {
                for (var c = 0; c < 49; c++) {
                    ctx.fillStyle = ((r + c) % 2 === 0) ? lightSq : darkSq
                    ctx.fillRect(c * tile, r * tile, tile + 0.2, tile + 0.2)
                }
            }
            ctx.restore()

            // Subtle capsule border
            ctx.strokeStyle = isDark ? "rgba(255,255,255,0.12)" : "rgba(0,0,0,0.12)"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 10.5, 10.5)
            ctx.stroke()

            // Circular ring knob centered at (178, 11)
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 2.4
            ctx.beginPath()
            ctx.arc(178, 11, 8.6, 0, Math.PI * 2)
            ctx.stroke()

            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.35)" : "rgba(0,0,0,0.22)"
            ctx.lineWidth = 0.7
            ctx.beginPath()
            ctx.arc(178, 11, 9.9, 0, Math.PI * 2)
            ctx.stroke()
        }
    }

    // Opacity enabled field (384, 337, 50x22)
    Rectangle {
        x: 383
        y: 336
        width: 52
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                text: root.opacityText
                onTextEdited: root.opacityText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Divider rule (20, 370.5, 414x1)
    Rectangle {
        x: 20
        y: 370.5
        width: 414
        height: 1
        color: root.ruleColor
    }

    // Large current-color swatch (20, 383, 32x28)
    Rectangle {
        x: 20
        y: 383
        width: 32
        height: 28
        radius: 6
        color: root.currentColor
        border.width: 1
        border.color: root.dk ? root.currentColor : root.swatchBorder
    }

    // Original Ambrosia eyedropper button (25.5, 418, 21x21)
    Canvas {
        x: 25.5
        y: 418
        width: 21
        height: 21
        property color ink: root.eyedropperInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.fillStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            // Bulb
            ctx.beginPath()
            ctx.arc(15.5, 5.5, 2.6, 0, Math.PI * 2)
            ctx.fill()
            // Collar
            ctx.beginPath()
            ctx.moveTo(11.0, 6.2)
            ctx.lineTo(14.8, 10.0)
            ctx.stroke()
            // Barrel & tip
            ctx.beginPath()
            ctx.moveTo(12.2, 8.8)
            ctx.lineTo(6.0, 15.0)
            ctx.lineTo(4.2, 16.8)
            ctx.lineTo(6.0, 15.0)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.eyedropperClicked()
        }
    }

    // 3x19 favorite swatch grid (x=57 + c*19, y=383 + r*19, 17x17, r=4)
    Repeater {
        model: 57
        Rectangle {
            readonly property int col: index % 19
            readonly property int row: Math.floor(index / 19)
            x: 57 + col * 19
            y: 383 + row * 19
            width: 17
            height: 17
            radius: 4
            color: "transparent"
            border.width: 1
            border.color: root.swatchBorder
        }
    }

    // Cancel (290, 446, 66x24)
    Rectangle {
        x: 290
        y: 446
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK (368, 446, 66x24)
    Rectangle {
        x: 368
        y: 446
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
