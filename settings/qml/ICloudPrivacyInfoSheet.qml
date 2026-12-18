// ICloudPrivacyInfoSheet.qml — macOS 26 Setup Assistant iCloud and Privacy info sheet
// Nib: Setup Assistant.app/iCloudInfoSheet-win-500x190 (500x190)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 500
    implicitHeight: 190
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool loading: true
    property int phase: 0
    signal privacyClicked()
    signal okClicked()

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Canvas {
        id: icloudSpin
        x: 234; y: 66; width: 32; height: 32
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var darkCols = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightCols = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var cols = Theme.dark ? darkCols : lightCols
            ctx.lineWidth = 3.5
            ctx.lineCap = "round"
            var cx = 16, cy = 16
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 8.0 * Math.cos(a), cy + 8.0 * Math.sin(a))
                ctx.lineTo(cx + 14.0 * Math.cos(a), cy + 14.0 * Math.sin(a))
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { icloudSpin.requestPaint() } }
    }

    Rectangle {
        x: 20; y: 156; width: 180; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "About iCloud and Privacy"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.privacyClicked() }
    }

    Rectangle {
        x: 419; y: 156; width: 61; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
