import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string descriptionText: "Applet description"

    signal quitRequested()
    signal runRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color bodyInk: dark ? "#d8d7d7" : "#3a3a3a"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    implicitWidth: 480
    implicitHeight: 127

    Rectangle { anchors.fill: parent; color: root.groundColor }

    // Original Ambrosia sky-blue folder + alias badge vector art (20, 20, 58x58)
    Canvas {
        x: 20; y: 20; width: 58; height: 58
        property bool isDark: root.dark; onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
            // Back tab
            ctx.fillStyle = "#3ba9e6"
            ctx.beginPath(); ctx.roundedRect(2, 7, 22, 11, 3.5, 3.5); ctx.fill()
            ctx.beginPath(); ctx.roundedRect(2, 11, 54, 38, 5, 5); ctx.fill()
            // Front folder face
            var g = ctx.createLinearGradient(0, 15, 0, 50)
            g.addColorStop(0.0, "#64c6f7")
            g.addColorStop(1.0, "#3db2ef")
            ctx.fillStyle = g
            ctx.beginPath(); ctx.roundedRect(2, 15, 54, 35, 5, 5); ctx.fill()
            // Subtle top highlight
            ctx.strokeStyle = "rgba(255,255,255,0.35)"; ctx.lineWidth = 1
            ctx.beginPath(); ctx.moveTo(6, 15.5); ctx.lineTo(52, 15.5); ctx.stroke()
            // Alias badge circle (bottom-left)
            ctx.fillStyle = "#e6e7e9"
            ctx.beginPath(); ctx.arc(9.5, 48.5, 7.5, 0, Math.PI * 2); ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"; ctx.lineWidth = 0.8; ctx.stroke()
            // Curved alias arrow
            ctx.strokeStyle = "#181818"; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(6.8, 51.8); ctx.quadraticCurveTo(7.2, 46.8, 12.2, 46.8)
            ctx.moveTo(9.8, 44.5); ctx.lineTo(12.5, 46.8); ctx.lineTo(10.0, 49.1)
            ctx.stroke()
        }
    }

    Text {
        x: 86; y: 20; width: 376; height: 55
        text: root.descriptionText
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.bodyInk
    }

    // Quit (312, 83, 68x24) & Run (392, 83, 68x24)
    Rectangle {
        x: 312; y: 83; width: 68; height: 24; radius: 6
        color: quitMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Quit"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: quitMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.quitRequested() }
    }
    Rectangle {
        x: 392; y: 83; width: 68; height: 24; radius: 6
        color: runMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Run"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: runMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runRequested() }
    }
}
