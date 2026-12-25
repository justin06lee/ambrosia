import QtQuick
import Ambrosia

// AppKit Uncaught Exception Alert Sheet (AppKit.framework/NSExceptionAlert.nib, 479x333).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 479
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string alertTitle: "Internal Error"
    property string messageText: "An uncaught exception was raised. Choose \"Continue\" to continue running in an inconsistent state. Choose \"Crash\" to halt the application and file a bug with Crash Reporter. Choosing \"Crash\" will result in the loss of all unsaved data."
    property string detailsText: ""

    signal showDetailsClicked()
    signal crashClicked()
    signal continueClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e5e5e5" : "#262626"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: dk ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 sky-blue emblem (20, 20, 64x64)
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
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

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd2fb")
            fg.addColorStop(1.0, "#3cb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(6, 17, 52, 39, 4, 4)
            ctx.fill()

            ctx.fillStyle = "rgba(255, 255, 255, 0.35)"
            ctx.fillRect(9, 17.5, 46, 1)
        }
    }

    Text {
        x: 92
        y: 20
        width: 369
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
        x: 92
        y: 44
        width: 369
        height: 56
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 1.05
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // Bordered stack-trace text well (92, 108, 367x161)
    Rectangle {
        x: 92
        y: 108
        width: 367
        height: 161
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
            clip: true

            Text {
                anchors.fill: parent
                anchors.margins: 6
                text: root.detailsText
                font.family: Theme.monoFont
                font.pixelSize: 11
                wrapMode: Text.WrapAnywhere
                color: root.textPrimary
                renderType: Text.NativeRendering
            }
        }
    }

    component ActionButton: Rectangle {
        property string label: ""
        signal triggered()
        y: 289
        height: 24
        radius: 6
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

    ActionButton { x: 92; width: 102.5; label: "Show Details"; onTriggered: root.showDetailsClicked() }
    ActionButton { x: 308.5; width: 60; label: "Crash"; onTriggered: root.crashClicked() }
    ActionButton { x: 380.5; width: 78.5; label: "Continue"; onTriggered: root.continueClicked() }
}
