// macOS 27.3 Golden Gate Automator Play Narrated Slideshow duration pane — pixel-matched to
// Play Narrated Slideshow main.nib (302x47) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 302
    implicitHeight: 47
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property int durationSeconds: 5
    property int minDuration: 0
    property int maxDuration: 999
    signal durationEdited(int seconds)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color fieldBg: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color stepTop: dk ? "#353333" : "#ebebeb"
    readonly property color stepBot: dk ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepDiv: dk ? "#514f4f" : "#cbcbcb"
    readonly property color stepDivBot: dk ? "#484646" : "#d5d5d5"
    readonly property color stepChev: dk ? "#a4a3a3" : "#767676"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 13.5
        text: "Duration for photos without descriptions:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Numeric field (233, 8, 34x24, r=6)
    Rectangle {
        x: 233; y: 8; width: 34; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.durationSeconds)
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            clip: true; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
            onTextEdited: {
                var v = parseInt(text, 10)
                if (!isNaN(v)) {
                    root.durationSeconds = Math.max(root.minDuration, Math.min(root.maxDuration, v))
                    root.durationEdited(root.durationSeconds)
                }
            }
        }
    }

    // Stepper (274, 9, 17x20, r=5)
    Item {
        x: 274; y: 9; width: 17; height: 20
        Canvas {
            id: stepC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                var r = 5, w = width, h = height
                // Top half
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(w - r, 0); ctx.quadraticCurveTo(w, 0, w, r)
                ctx.lineTo(w, 10); ctx.lineTo(0, 10); ctx.lineTo(0, r); ctx.quadraticCurveTo(0, 0, r, 0)
                ctx.closePath(); ctx.fillStyle = root.stepTop; ctx.fill()
                ctx.restore()
                // Bottom half
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(0, 10); ctx.lineTo(w, 10); ctx.lineTo(w, h - r); ctx.quadraticCurveTo(w, h, w - r, h)
                ctx.lineTo(r, h); ctx.quadraticCurveTo(0, h, 0, h - r); ctx.closePath()
                ctx.fillStyle = root.stepBot; ctx.fill()
                ctx.restore()
                // Divider (exact 1 pt split across top/bottom halves)
                ctx.fillStyle = root.stepDiv; ctx.fillRect(3, 9.5, w - 6, 0.5)
                ctx.fillStyle = root.stepDivBot; ctx.fillRect(3, 10.0, w - 6, 0.5)
                // Chevrons
                ctx.strokeStyle = root.stepChev; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.6, 6.4); ctx.lineTo(8.5, 3.6); ctx.lineTo(11.4, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.6, 13.6); ctx.lineTo(8.5, 16.4); ctx.lineTo(11.4, 13.6); ctx.stroke()
            }
        }
        MouseArea {
            x: 0; y: 0; width: 17; height: 10; cursorShape: Qt.PointingHandCursor
            onClicked: { root.durationSeconds = Math.min(root.maxDuration, root.durationSeconds + 1); root.durationEdited(root.durationSeconds) }
        }
        MouseArea {
            x: 0; y: 10; width: 17; height: 10; cursorShape: Qt.PointingHandCursor
            onClicked: { root.durationSeconds = Math.max(root.minDuration, root.durationSeconds - 1); root.durationEdited(root.durationSeconds) }
        }
    }

    onDkChanged: stepC.requestPaint()
}
