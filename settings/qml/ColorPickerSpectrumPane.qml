// macOS 27.3 Golden Gate Color Panel Image/Spectrum picker pane (NSColorPickerUser-view-217x434).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 217
    implicitHeight: 434

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property var palettes: ["Spectrum", "Custom Image…"]
    property int paletteIndex: 0
    property real pickX: 0.5
    property real pickY: 0.49875
    signal paletteChanged(int index)
    signal optionsClicked()
    signal colorPicked(real nx, real ny)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 0; y: 0; width: 184; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.palettes[root.paletteIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: specChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.paletteIndex = (root.paletteIndex + 1) % root.palettes.length
                root.paletteChanged(root.paletteIndex)
            }
        }
    }

    Rectangle {
        x: 192; y: 0; width: 25; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Canvas {
            id: dotsCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.isDark ? "#dfdfdf" : "#232323"
                var xs = [7.75, 12.5, 17.25]
                for (var i = 0; i < xs.length; ++i) {
                    ctx.beginPath()
                    ctx.arc(xs[i], 11.75, 1.15, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.optionsClicked()
        }
    }

    Rectangle {
        id: well
        x: 0; y: 34; width: 217; height: 400; radius: 6
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#343434" : "#e6e6e6"

        Canvas {
            id: reticle
            anchors.fill: parent
            property bool darkMode: root.isDark
            property real cx: root.pickX * width
            property real cy: root.pickY * height
            onDarkModeChanged: requestPaint()
            onCxChanged: requestPaint()
            onCyChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var x = Math.round(cx * 2) / 2
                var y = Math.round(cy * 2) / 2
                ctx.strokeStyle = "#7b7b7b"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.arc(x, y, 5.0, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(x - 7.5, y); ctx.lineTo(x + 7.5, y)
                ctx.moveTo(x, y - 7.5); ctx.lineTo(x, y + 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            function updatePick(mx, my) {
                root.pickX = Math.max(0.05, Math.min(0.95, mx / width))
                root.pickY = Math.max(0.05, Math.min(0.95, my / height))
                root.colorPicked(root.pickX, root.pickY)
            }
            onPressed: function(m) { updatePick(m.x, m.y) }
            onPositionChanged: function(m) { if (pressed) updatePick(m.x, m.y) }
        }
    }
}
