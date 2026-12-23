// macOS 27.3 Golden Gate System Settings ▸ Bluetooth ▸ AirPods ▸ Press & Hold Options pane.
// Pixel-matched against macOS 27.3 AudioOptionsViewClickHold-view-363x91 (363×91 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 363
    implicitHeight: 91
    width: implicitWidth
    height: implicitHeight

    property bool volumeControlEnabled: true
    property string leftAction: "---------"
    property string rightAction: "---------"
    property var actions: ["---------", "Noise Control", "Siri"]

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"
    readonly property color chkCheckedFill: dark ? "#424141" : "#dbdbdb"
    readonly property color chkUncheckedFill: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 158
        y: 5
        text: "Press & Hold:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Volume Control checkbox (x:247.5 y:5 16×16)
    Rectangle {
        x: 247.5
        y: 5
        width: 16
        height: 16
        radius: 4
        color: root.volumeControlEnabled ? root.chkCheckedFill : root.chkUncheckedFill

        Canvas {
            id: volChk
            anchors.fill: parent
            visible: root.volumeControlEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { volChk.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.volumeControlEnabled = !root.volumeControlEnabled
        }
    }

    Text {
        x: 269
        y: 5
        text: "Volume Control"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    component AirPodPopup: Rectangle {
        id: popRoot
        property string value: "---------"
        signal cycled()
        x: 260.5
        width: 102.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: popRoot.value
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: chev
            x: parent.width - 20
            y: 4
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.7); ctx.lineTo(10.5, 6.2)
                ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.3); ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: popRoot.cycled()
        }
    }

    Text {
        x: 100
        y: 37
        text: "Press & Hold Left AirPod:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
    AirPodPopup {
        y: 33
        value: root.leftAction
        onCycled: {
            var i = root.actions.indexOf(root.leftAction)
            root.leftAction = root.actions[(i + 1) % root.actions.length]
        }
    }

    Text {
        x: 92
        y: 71
        text: "Press & Hold Right AirPod:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
    AirPodPopup {
        y: 67
        value: root.rightAction
        onCycled: {
            var i = root.actions.indexOf(root.rightAction)
            root.rightAction = root.actions[(i + 1) % root.actions.length]
        }
    }
}
