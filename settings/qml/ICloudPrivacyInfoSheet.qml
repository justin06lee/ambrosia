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

    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: icloudSpin.requestPaint()

    Canvas {
        id: icloudSpin
        x: 234; y: 66; width: 32; height: 32
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkCols = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightCols = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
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
