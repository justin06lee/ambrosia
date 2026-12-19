// macOS 26 Photo Booth Still review control bar — pixel-matched to
// Photo Booth MainMenu-Still_t0i1-720x60 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 720
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property int captureMode: 1 // 0 = 4-up, 1 = Still, 2 = Movie

    signal captureModeSelected(int mode)
    signal shareRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Bottom-left 3-segment capture mode control
    Rectangle {
        x: 2
        y: 40
        width: 90
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Rectangle {
            x: root.captureMode * 30
            y: 0
            width: 30
            height: 24
            radius: 6
            color: root.dk ? "#565656" : "#d6d6d6"
        }

        Repeater {
            model: 3
            delegate: MouseArea {
                required property int index
                x: index * 30
                y: 0
                width: 30
                height: 24
                onClicked: {
                    root.captureMode = index
                    root.captureModeSelected(index)
                }
            }
        }
    }

    // Right Share button
    Rectangle {
        x: 662
        y: 18
        width: 39
        height: 24
        radius: 6
        color: shareMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

        Canvas {
            id: shareIcon
            anchors.centerIn: parent
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e4e4e4" : "#303030"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Up arrow
                ctx.beginPath()
                ctx.moveTo(7.0, 1.5); ctx.lineTo(7.0, 10.0)
                ctx.moveTo(4.0, 4.5); ctx.lineTo(7.0, 1.5); ctx.lineTo(10.0, 4.5)
                ctx.stroke()
                // Tray box with top opening
                ctx.beginPath()
                ctx.moveTo(4.5, 6.0)
                ctx.lineTo(3.2, 6.0)
                ctx.quadraticCurveTo(2.0, 6.0, 2.0, 7.2)
                ctx.lineTo(2.0, 13.3)
                ctx.quadraticCurveTo(2.0, 14.5, 3.2, 14.5)
                ctx.lineTo(10.8, 14.5)
                ctx.quadraticCurveTo(12.0, 14.5, 12.0, 13.3)
                ctx.lineTo(12.0, 7.2)
                ctx.quadraticCurveTo(12.0, 6.0, 10.8, 6.0)
                ctx.lineTo(9.5, 6.0)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { shareIcon.requestPaint() } }
        }

        MouseArea {
            id: shareMa
            anchors.fill: parent
            onClicked: root.shareRequested()
        }
    }
}
