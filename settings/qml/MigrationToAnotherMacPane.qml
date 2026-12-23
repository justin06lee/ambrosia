// MigrationToAnotherMacPane.qml — macOS 27.3 Golden Gate Migration Assistant "To Another Mac" transfer wait view
// Nib: Setup Assistant.app/To Another Mac View.nib (648x359)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 648
    implicitHeight: 359
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool spinning: false
    property int phase: 0
    property string wirelessNetwork: "DNL Wi-Fi Name"
    property string statusText: "<DNL> Status Text"

    color: dark ? "#242222" : "#ffffff"

    onDarkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 80
        repeat: true
        running: root.spinning
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Text {
        x: 0.5
        y: 21
        text: "Make sure your other Mac is connected to this Mac or on the same network."
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 0.5
        y: 53
        width: 644
        text: "Open the Applications folder, then the Utilities folder, open the Migration Assistant app and select \"From a\nMac\" to transfer information."
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    Text {
        visible: root.wirelessNetwork.length > 0
        x: 0.5
        y: 104
        text: "Current Wireless Network:"
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        visible: root.wirelessNetwork.length > 0
        x: 165.5
        y: 104
        text: root.wirelessNetwork
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Canvas {
        id: spinnerCanvas
        x: 0
        y: 338
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cx = 8.0
            var cy = 8.0
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = ((i + root.phase) % 8) * Math.PI / 4 - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
    }

    Text {
        visible: root.statusText.length > 0
        x: 24
        y: 338
        text: root.statusText
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
