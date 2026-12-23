import QtQuick
import Ambrosia

// Grapher 3D Vector Field Mark inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×72 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string markShape: "Sphere"
    property real markSize: 1.0         // 0 .. 2
    property bool proportional: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 300
    implicitHeight: 72

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text { x: 18; y: 9; width: 36; height: 14; text: "Mark:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 126; y: 6; width: 154; height: 20; radius: 6
        color: popMa.pressed ? root.popPressed : root.popFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: root.markShape
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.markShape = root.markShape === "Sphere" ? "Box" : "Sphere"
        }
    }

    Text { x: 18; y: 32; width: 32; height: 14; text: "Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Item {
        x: 126; y: 32; width: 154; height: 14
        readonly property real frac: Math.max(0, Math.min(1, root.markSize / 2.0))
        readonly property real knobX: Math.round(frac * (width - 18))

        Rectangle { x: 0; y: 5; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 5; width: Math.max(4, parent.knobX + 9); height: 4; radius: 2; color: root.trackFill }
        Rectangle {
            x: parent.knobX; y: 0.5; width: 18; height: 13; radius: 6.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 9) / Math.max(1, width - 18)))
                root.markSize = f * 2.0
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    Item {
        x: 162; y: 52; width: 88; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.proportional ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.proportional
                property color tc: root.chkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Proportional"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.proportional = !root.proportional
        }
    }
}
