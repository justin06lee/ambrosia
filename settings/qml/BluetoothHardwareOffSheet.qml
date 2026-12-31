// macOS 27.3 Bluetooth Hardware is Off validation sheet.
// Pixel-matched against macOS 27.3 IOBluetoothUI/HardwareValidation.nib (481×133 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 481
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight

    property bool hostedInSheet: false
    signal leaveOffRequested()
    signal turnOnRequested()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.leaveOffRequested()
    }

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color btnTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Vector Bluetooth squircle icon (x:26 y:24 w:52 h:52)
    Canvas {
        id: btIcon
        anchors.left: parent.left; anchors.leftMargin: 26
        y: 24
        width: 52
        height: 52
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var r = 12, w = width, h = height
            var grad = ctx.createLinearGradient(0, 0, 0, h)
            grad.addColorStop(0.00, "#0cb2fa")
            grad.addColorStop(0.25, "#0aa6fa")
            grad.addColorStop(0.50, "#0694fc")
            grad.addColorStop(0.75, "#0483fc")
            grad.addColorStop(1.00, "#0275fc")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(r, 0)
            ctx.lineTo(w - r, 0)
            ctx.arcTo(w, 0, w, r, r)
            ctx.lineTo(w, h - r)
            ctx.arcTo(w, h, w - r, h, r)
            ctx.lineTo(r, h)
            ctx.arcTo(0, h, 0, h - r, r)
            ctx.lineTo(0, r)
            ctx.arcTo(0, 0, r, 0, r)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 3.1
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(17.5, 17.5)
            ctx.lineTo(34.0, 34.0)
            ctx.lineTo(26.0, 42.0)
            ctx.lineTo(26.0, 10.0)
            ctx.lineTo(34.0, 18.0)
            ctx.lineTo(17.5, 34.5)
            ctx.stroke()
        }
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 92
        y: 20
        text: qsTr("Bluetooth Hardware is Off")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 92
        y: 44
        width: 360
        wrapMode: Text.WordWrap
        text: qsTr("In order to use this application, the Bluetooth hardware must be on.\nDo you want to turn it on?")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.06
    }

    // Leave Bluetooth Off (x:152 y:90 w:152 h:24)
    Rectangle {
        objectName: "btLeaveOffBtn"
        anchors.left: parent.left; anchors.leftMargin: 152
        y: 90
        width: 152
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Leave Bluetooth Off")
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark)
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.leaveOffRequested()
        }
    }

    // Turn Bluetooth On (x:316 y:90 w:145 h:24)
    Rectangle {
        objectName: "btTurnOnBtn"
        anchors.left: parent.left; anchors.leftMargin: 316
        y: 90
        width: 145
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Turn Bluetooth On")
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark)
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.turnOnRequested()
        }
    }
}
