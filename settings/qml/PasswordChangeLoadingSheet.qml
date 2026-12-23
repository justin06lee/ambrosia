import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Password Change Loading Sheet — pixel-matched to MMPasswordChangeWebView-win-367x344 (367x344pt)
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
    color: dark ? "#242222" : "#ffffff"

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
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cols = isDark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            ctx.lineCap = "round"
            ctx.lineWidth = 3.4
            for (var i = 0; i < 8; i++) {
                var idx = (i - curPhase + 8) % 8
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(16 + Math.cos(ang) * 8.2, 16 + Math.sin(ang) * 8.2)
                ctx.lineTo(16 + Math.cos(ang) * 14.3, 16 + Math.sin(ang) * 14.3)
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
            ? (root.dark ? "#353333" : "#ebebeb")
            : (root.dark ? "#242222" : "#ffffff")
        border.width: 1
        border.color: root.dark ? "#2f2d2d" : "#f2f2f2"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
