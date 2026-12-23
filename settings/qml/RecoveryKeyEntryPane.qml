// RecoveryKeyEntryPane.qml — macOS 27.3 iCloud CDP Recovery Key entry & verification view
// Nib: AuthKitUI.framework/AKiCDPRecoveryKeyViewController-view-450x250 (450x250)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string recoveryKey: ""
    property bool busy: true
    property bool showError: false
    property string forgotLinkText: "Don't have your recovery key?"
    signal forgotKeyClicked()

    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color spinInk: dark ? "#605f5f" : "#b9b9b9"

    onDarkChanged: rkSpin.requestPaint()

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
                color: root.dark ? "#fbfbfb" : "#050505"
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
        color: root.dark ? "#ff453a" : "#ff3b30"
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 56
        text: root.forgotLinkText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: Theme.accent.bg
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotKeyClicked()
        }
    }

    // Centered 8-blade progress spinner (16x16)
    Canvas {
        id: rkSpin
        visible: root.busy
        x: 217; y: 80; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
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
    }
}
