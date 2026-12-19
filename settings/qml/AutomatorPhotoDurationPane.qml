import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 302
    implicitHeight: 47
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property int durationSeconds: 999
    property int minDuration: 0
    property int maxDuration: 999
    signal durationEdited(int seconds)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"
    readonly property color stepTop: dk ? "#303030" : "#e3e3e3"
    readonly property color stepBot: dk ? "#262626" : "#ececec"
    readonly property color stepDiv: dk ? "#464646" : "#cccccc"
    readonly property color stepChev: dk ? "#b6b6b6" : "#626262"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 13
        text: "Duration for photos without descriptions:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // Numeric field (232.5, 8, 34x24, r=6)
    Rectangle {
        x: 232.5; y: 8; width: 34; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.durationSeconds)
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12
            clip: true; renderType: Text.QtRendering
            onTextEdited: {
                var v = parseInt(text, 10)
                if (!isNaN(v)) {
                    root.durationSeconds = Math.max(root.minDuration, Math.min(root.maxDuration, v))
                    root.durationEdited(root.durationSeconds)
                }
            }
        }
    }

    // Stepper (273.5, 9, 17x20, r=5)
    Item {
        x: 273.5; y: 9; width: 17; height: 20
        Canvas {
            id: stepC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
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
                // Divider
                ctx.fillStyle = root.stepDiv; ctx.fillRect(3, 9.5, w - 6, 1)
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
