import QtQuick
import Ambrosia

// AppKit Vertical System Alert Sheet (AppKit.framework/NSAlertPanel.nib, 260x328).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 260
    implicitHeight: 328
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string alertTitle: "Alert"
    property string informativeText: "Informative text"
    property string suppressionText: "<Do not show this message again>"
    property bool suppressChecked: false
    property string primaryLabel: "Primary"
    property string secondaryLabel: "Secondary"
    property string cancelLabel: "Cancel"

    signal helpClicked()
    signal primaryClicked()
    signal secondaryClicked()
    signal cancelClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular ? help button (220.5, 16.5, 28x28)
    Rectangle {
        x: 220.5
        y: 16.5
        width: 28
        height: 28
        radius: 14
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Original Ambrosia sky-blue folder emblem (98, 26, 64x64)
    Canvas {
        x: 98
        y: 26
        width: 64
        height: 64
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back tab
            var bg = ctx.createLinearGradient(0, 8, 0, 56)
            bg.addColorStop(0.0, "#5cc5f6")
            bg.addColorStop(1.0, "#2da5e4")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(22, 8)
            ctx.quadraticCurveTo(25, 8, 27, 11)
            ctx.lineTo(29, 13)
            ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17)
            ctx.lineTo(58, 52)
            ctx.quadraticCurveTo(58, 56, 54, 56)
            ctx.lineTo(10, 56)
            ctx.quadraticCurveTo(6, 56, 6, 52)
            ctx.closePath()
            ctx.fill()

            // Front flap
            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd2fb")
            fg.addColorStop(1.0, "#3cb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(6, 17, 52, 39, 4, 4)
            ctx.fill()

            // Top specular hairline on flap
            ctx.fillStyle = "rgba(255, 255, 255, 0.35)"
            ctx.fillRect(9, 17.5, 46, 1)
        }
    }

    Text {
        x: 20
        y: 116
        width: 220
        height: 16
        text: root.alertTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 140
        width: 220
        height: 16
        text: root.informativeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Suppression checkbox (20, 164.5, 16x16)
    Item {
        x: 20
        y: 164.5
        width: 218
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.suppressChecked ? root.cbOn : root.cbOff

            Canvas {
                visible: root.suppressChecked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 196
            height: 16
            text: root.suppressionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.suppressChecked = !root.suppressChecked
        }
    }

    component PillButton: Rectangle {
        property string label: ""
        signal triggered()
        x: 10
        width: 240
        height: 28
        radius: 14
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    PillButton { y: 200; label: root.primaryLabel; onTriggered: root.primaryClicked() }
    PillButton { y: 240; label: root.secondaryLabel; onTriggered: root.secondaryClicked() }
    PillButton { y: 280; label: root.cancelLabel; onTriggered: root.cancelClicked() }
}
