// ICloudPrivacyInfoSheet.qml — macOS 27.3 Setup Assistant iCloud and Privacy info sheet
// Nib: Setup Assistant.app/iCloudInfoSheet.nib (500x190)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 500
    implicitHeight: 190
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool loading: true
    property int phase: 0
    signal privacyClicked()
    signal okClicked()

    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    onDarkChanged: icloudSpin.requestPaint()

    Canvas {
        id: icloudSpin
        x: 234; y: 66; width: 32; height: 32
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var darkCols = ["#6d6c6c", "#2d2c2c", "#373636", "#414040", "#4b4949", "#545454", "#5c5c5c", "#656464"]
            var lightCols = ["#c5c5c5", "#f9f9f9", "#f1f1f1", "#eaeaea", "#e3e3e3", "#dbdbdb", "#d4d4d4", "#cdcdcd"]
            var cols = root.dark ? darkCols : lightCols
            ctx.lineWidth = 3.5
            ctx.lineCap = "round"
            var cx = 16, cy = 16
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 8.25 * Math.cos(a), cy + 8.25 * Math.sin(a))
                ctx.lineTo(cx + 14.25 * Math.cos(a), cy + 14.25 * Math.sin(a))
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
