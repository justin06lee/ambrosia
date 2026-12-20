// LocationServicesInfoSheet.qml — macOS 27.3 Golden Gate Setup Assistant Location Services info sheet
// Nib: Setup Assistant.app/CoreLocationInfoSheet-win-500x370 (500x370)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 500
    implicitHeight: 370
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

    Canvas {
        id: locSpinner
        x: 234; y: 148.5; width: 32; height: 32
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var darkCols = ["#6d6c6c", "#2f2d2d", "#363434", "#3d3b3b", "#454444", "#4d4b4b", "#565454", "#656464"]
            var lightCols = ["#c5c5c5", "#f5f5f5", "#f0f0f0", "#eaeaea", "#e3e3e3", "#dcdcdc", "#d5d5d5", "#cdcdcd"]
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
        Connections {
            target: root
            function onDarkChanged() { locSpinner.requestPaint() }
        }
    }

    Rectangle {
        x: 20; y: 329.5; width: 245.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "About Location Services and Privacy"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.privacyClicked() }
    }

    Rectangle {
        x: 419; y: 329.5; width: 61; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
