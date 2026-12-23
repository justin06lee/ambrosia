import QtQuick
import Ambrosia

// Setup Assistant computer-to-computer migration progress pane (macOS 27.3 Migration Progress View, 744x384).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string sourceName: "Source Computer"
    property string targetName: "This Computer"
    property string statusText: "Transferring your information..."
    property string bytesRemaining: "Calculating size..."
    property string timeRemaining: "Estimating time remaining..."
    property string connectionType: "Wi-Fi"
    property string connectionName: "Home Network"
    property string connectionHint: "Connect an Ethernet cable for faster transfer."
    property real progress: 0.0

    implicitWidth: 744
    implicitHeight: 384
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color arrowInk: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color barRim: root.dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: root.dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: root.matchNib ? "#aaaaaa" : "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-aluminum compact desktop workstation emblem (96x96)
    component MiniWorkstationIcon: Canvas {
        width: 96
        height: 96
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Top chamfered deck
            var topG = ctx.createLinearGradient(0, 28, 0, 44)
            topG.addColorStop(0.0, "#eef0f2")
            topG.addColorStop(1.0, "#c8ccd0")
            ctx.fillStyle = topG
            ctx.beginPath()
            ctx.moveTo(20, 28)
            ctx.lineTo(76, 28)
            ctx.quadraticCurveTo(84, 28, 86, 39)
            ctx.lineTo(10, 39)
            ctx.quadraticCurveTo(12, 28, 20, 28)
            ctx.closePath()
            ctx.fill()

            // Brushed-aluminum front chassis
            var bodyG = ctx.createLinearGradient(10, 0, 86, 0)
            bodyG.addColorStop(0.0, "#b8bcc0")
            bodyG.addColorStop(0.22, "#e8ebee")
            bodyG.addColorStop(0.5, "#d6dade")
            bodyG.addColorStop(0.78, "#eceff2")
            bodyG.addColorStop(1.0, "#aeb2b6")
            ctx.fillStyle = bodyG
            ctx.beginPath()
            ctx.roundedRect(10, 38, 76, 32, 6, 6)
            ctx.fill()

            // Subtle recessed base shadow
            ctx.fillStyle = "#5a5d60"
            ctx.beginPath()
            ctx.roundedRect(16, 69, 64, 3, 1.5, 1.5)
            ctx.fill()

            // Front dual USB-C ports, status LED, and audio jack
            ctx.fillStyle = "#2b2c2e"
            ctx.beginPath(); ctx.roundedRect(24, 52, 2.5, 7, 1.2, 1.2); ctx.fill()
            ctx.beginPath(); ctx.roundedRect(33, 52, 2.5, 7, 1.2, 1.2); ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath(); ctx.arc(62, 56, 1.1, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#222325"
            ctx.beginPath(); ctx.arc(71, 56, 2.0, 0, Math.PI * 2); ctx.fill()
        }
    }

    MiniWorkstationIcon { x: 24; y: 17 }
    MiniWorkstationIcon { x: 220; y: 17 }

    // Transfer arrow (x=150, y=48, w=40, h=32)
    Canvas {
        x: 150
        y: 48
        width: 40
        height: 32
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowInk
            ctx.lineWidth = 2.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4, 16); ctx.lineTo(34, 16)
            ctx.moveTo(22, 4); ctx.lineTo(35, 16); ctx.lineTo(22, 28)
            ctx.stroke()
        }
    }

    Text {
        x: 4; y: 121; width: 136; height: 16
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<DNL> Source Name" : root.sourceName
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13
    }

    Text {
        x: 236.5; y: 121; width: 63; height: 16
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "This Mac" : root.targetName
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13
    }

    Text {
        x: 0; y: 200; width: 728; height: 16; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<DNL- Status>>" : root.statusText
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13
    }

    // Progress bar (x=0, y=242, w=382, h=8)
    Rectangle {
        x: 0; y: 242; width: 382; height: 8; radius: 4; color: root.barRim
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5; color: root.barTrack; clip: true
            Rectangle {
                x: 0; y: 0
                width: root.matchNib ? 3.5 : Math.max(0, Math.min(parent.width, parent.width * root.progress))
                height: parent.height; radius: 3.5; color: root.barFill
            }
        }
    }

    Text {
        x: 0; y: 276; width: 728; height: 16; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<somesuch bytes remaining...>>" : root.bytesRemaining
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13
    }

    Text {
        x: 0; y: 302; width: 728; height: 16; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<somesuch time remaining...>>" : root.timeRemaining
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13
    }

    Text {
        x: 0; y: 338; width: 109; height: 14; verticalAlignment: Text.AlignVCenter
        text: "Current connection:"
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 11
    }

    Text {
        x: 133; y: 338; width: 55; height: 14; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<WiFi>>" : root.connectionType
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 11
    }

    Text {
        x: 189; y: 338; width: 197; height: 14; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<WiFi Network Name>>" : root.connectionName
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 11
    }

    Text {
        x: 0; y: 360; width: 386; height: 14; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<<Suggest Not WiFi>>" : root.connectionHint
        color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 11
    }
}
