import QtQuick
import Ambrosia

// macOS 26 Password Change Loading Sheet — pixel-matched to MMPasswordChangeWebView-win-367x344 (367x344pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool spinning: false
    property int phase: 0
    signal cancelled()

    width: 367
    height: 344
    implicitWidth: 367
    implicitHeight: 344
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    Canvas {
        id: spinnerCanvas
        x: 167.5
        y: 156
        width: 32
        height: 32
        property bool isDark: root.dark
        property int curPhase: root.phase
        onIsDarkChanged: requestPaint()
        onCurPhaseChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var cols = isDark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            ctx.lineCap = "round"
            ctx.lineWidth = 3.4
            for (var i = 0; i < 8; i++) {
                var idx = (i - curPhase + 8) % 8
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(16 + Math.cos(ang) * 7.5, 16 + Math.sin(ang) * 7.5)
                ctx.lineTo(16 + Math.cos(ang) * 14.0, 16 + Math.sin(ang) * 14.0)
                ctx.stroke()
            }
        }
    }

    Rectangle {
        x: 238
        y: 304
        width: 109
        height: 20
        radius: 5
        color: cancelMa.pressed
            ? (root.dark ? "#2c2c2c" : "#e6e6e6")
            : (root.dark ? "#1e1e1e" : "#f6f6f6")
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
