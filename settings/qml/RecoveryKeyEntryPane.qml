// RecoveryKeyEntryPane.qml — macOS 26 iCloud CDP Recovery Key entry & verification view
// Nib: AuthKitUI.framework/AKiCDPRecoveryKeyViewController-view-450x250 (450x250)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string recoveryKey: ""
    property bool busy: true
    property bool showError: false

    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color spinInk: Theme.dark ? "#5c5c5c" : "#b2b2b2"

    // Clipped top edge matches NSTextField at y=0 (outer border clipped at y=-1)
    Item {
        x: 24; y: 0; width: 402; height: 25
        clip: true
        Rectangle {
            x: 0; y: -1; width: 402; height: 26; radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                x: 6; y: 1; width: parent.width - 12; height: 24
                text: root.recoveryKey
                onTextChanged: root.recoveryKey = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Theme.dark ? "#ffffff" : "#000000"
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }
    }

    Text {
        visible: root.showError
        x: 95; y: 32; width: 260; height: 16
        text: "The recovery key you entered is not valid."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: Theme.dark ? "#ff453a" : "#ff3b30"
        horizontalAlignment: Text.AlignHCenter
    }

    // Centered 8-blade progress spinner (16x16)
    Canvas {
        id: rkSpin
        visible: root.busy
        x: 217; y: 80; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = root.spinInk
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            var cx = 8, cy = 8
            for (var i = 0; i < 8; i++) {
                var a = i * Math.PI / 4
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.5, cy + Math.sin(a) * 3.5)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
        Connections {
            target: Theme
            function onDarkChanged() { rkSpin.requestPaint() }
        }
    }
}
