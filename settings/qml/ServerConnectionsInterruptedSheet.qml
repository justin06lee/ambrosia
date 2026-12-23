// macOS 27.3 Golden Gate Server Connections Interrupted sheet (FSDisconnect.loginPlugin DisconnectFS.nib 261x148).
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 261
    implicitHeight: 148

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false

    property string headingText: "Server connections interrupted:"
    property var servers: []

    signal ignored()
    signal disconnectAllRequested()

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: root.dark ? "#fbfbfb" : "#050505"
    readonly property color inkControl: root.dark ? "#e5e5e5" : "#222222"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: root.dark ? "#464444" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia caution triangle emblem (x=17, y=10, 28x28)
    Canvas {
        id: cautionBadge
        x: 17
        y: 10
        width: 28
        height: 28
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            // Outer rounded caution triangle rim
            ctx.beginPath()
            ctx.moveTo(14.0, 2.2)
            ctx.quadraticCurveTo(15.6, 2.2, 16.5, 3.8)
            ctx.lineTo(25.9, 21.5)
            ctx.quadraticCurveTo(27.0, 23.8, 24.4, 24.5)
            ctx.lineTo(3.6, 24.5)
            ctx.quadraticCurveTo(1.0, 23.8, 2.1, 21.5)
            ctx.lineTo(11.5, 3.8)
            ctx.quadraticCurveTo(12.4, 2.2, 14.0, 2.2)
            ctx.closePath()
            ctx.fillStyle = root.dark ? "#e4e4e4" : "#d9d9d9"
            ctx.fill()

            // Inner amber-gold gradient fill
            ctx.beginPath()
            ctx.moveTo(14.0, 3.6)
            ctx.quadraticCurveTo(15.1, 3.6, 15.8, 4.9)
            ctx.lineTo(24.5, 21.3)
            ctx.quadraticCurveTo(25.2, 22.9, 23.4, 23.2)
            ctx.lineTo(4.6, 23.2)
            ctx.quadraticCurveTo(2.8, 22.9, 3.5, 21.3)
            ctx.lineTo(12.2, 4.9)
            ctx.quadraticCurveTo(12.9, 3.6, 14.0, 3.6)
            ctx.closePath()
            var grad = ctx.createLinearGradient(0, 3.5, 0, 23.5)
            grad.addColorStop(0.0, "#ffd432")
            grad.addColorStop(1.0, "#e6a600")
            ctx.fillStyle = grad
            ctx.fill()

            // Exclamation stem
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(12.9, 9.2, 2.2, 8.0, 1.1, 1.1)
            ctx.fill()

            // Exclamation dot
            ctx.beginPath()
            ctx.arc(14.0, 19.8, 1.35, 0, Math.PI * 2)
            ctx.fill()
            ctx.restore()
        }
        Connections {
            target: root
            function onDarkChanged() { cautionBadge.requestPaint() }
        }
    }

    // Bold heading (x=53, y=20, 195x14, 11pt Bold)
    Text {
        x: 55
        y: 20
        width: 193
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.inkPrimary
    }

    // Bordered table well (NSScrollView x=15, y=53, 231x48)
    Rectangle {
        x: 15
        y: 53
        width: 231
        height: 48
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Ignore button (x=15, y=113, 53.5x20, r=5, 11pt)
    Rectangle {
        x: 15
        y: 113
        width: 53.5
        height: 20
        radius: 5
        color: ignoreMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Ignore"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        MouseArea {
            id: ignoreMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignored()
        }
    }

    // Disconnect All button (x=150.5, y=113, 95.5x20, r=5, 11pt)
    Rectangle {
        x: 150.5
        y: 113
        width: 95.5
        height: 20
        radius: 5
        color: discMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Disconnect All"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        MouseArea {
            id: discMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.disconnectAllRequested()
        }
    }
}
