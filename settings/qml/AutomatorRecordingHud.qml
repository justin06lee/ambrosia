// macOS 27.3 Golden Gate Automator Recording mini HUD (AMMiniDisplay.nib 258x56).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 258
    implicitHeight: 56

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string statusText: "Automator: Recording"
    property int activeDot: 4
    signal stopClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 62.5
        y: 10.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fbfbfb" : "#050505"
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Canvas {
        id: dotsCanvas
        x: 64
        y: 32
        width: 130
        height: 12
        property bool darkMode: root.isDark
        property int active: root.activeDot
        onDarkModeChanged: requestPaint()
        onActiveChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var xs = [7.25, 30.25, 53.25, 76.25, 99.25, 122.25]
            var cy = 4.75
            var r = 2.75
            for (var i = 0; i < xs.length; i++) {
                ctx.beginPath()
                ctx.arc(xs[i], cy, r, 0, Math.PI * 2)
                if (i === root.activeDot) {
                    ctx.fillStyle = "#595959"
                } else {
                    var g = ctx.createLinearGradient(0, cy - r, 0, cy + r)
                    if (root.isDark) {
                        g.addColorStop(0.0, "#141414")
                        g.addColorStop(0.55, "#232323")
                        g.addColorStop(1.0, "#353535")
                    } else {
                        g.addColorStop(0.0, "#161515")
                        g.addColorStop(0.55, "#212020")
                        g.addColorStop(1.0, "#383838")
                    }
                    ctx.fillStyle = g
                }
                ctx.fill()
            }
        }
    }

    Canvas {
        id: stopCanvas
        x: 215
        y: 11
        width: 34
        height: 34
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 17.0
            var cy = 16.5
            var r = 14.5

            // Subtle outer ring
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            var g = ctx.createLinearGradient(0, cy - r, 0, cy + r)
            if (root.isDark) {
                g.addColorStop(0.0, "#393737")
                g.addColorStop(1.0, "#252424")
            } else {
                g.addColorStop(0.0, "#b8b8b8")
                g.addColorStop(1.0, "#afafaf")
            }
            ctx.fillStyle = g
            ctx.fill()

            ctx.lineWidth = 1.25
            ctx.strokeStyle = root.isDark ? "#9e9e9e" : "#dcdcdc"
            ctx.stroke()

            // Crisp centered white stop square
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(13.0, 12.5, 8.0, 8.0)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stopClicked()
        }
    }
}
