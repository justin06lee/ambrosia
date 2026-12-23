// macOS 27.3 Golden Gate ImageKit Picture Taker zoom & effects slider bar — pixel-matched to
// IKPTEditorView-slider_t0i0-240x52 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 240
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property real zoom: 0.0

    signal effectsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Zoom out (-)
    Item {
        x: 18
        y: 16
        width: 20
        height: 20

        Rectangle {
            x: 5.5
            y: 9.5
            width: 9
            height: 1
            color: root.dark ? "#999898" : "#838383"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.zoom = Math.max(0.0, root.zoom - 0.1)
        }
    }

    // Zoom slider
    Item {
        x: 44
        y: 19
        width: 128
        height: 14

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 4
            radius: 2
            color: root.dark ? "#393838" : "#e6e6e6"
        }

        Rectangle {
            visible: root.zoom > 0.001
            x: 0
            y: 5
            width: Math.round(root.zoom * (parent.width - 18)) + 9
            height: 4
            radius: 2
            color: root.dark ? "#565454" : "#c5c5c5"
        }

        Rectangle {
            x: Math.round(root.zoom * (parent.width - width))
            y: 0
            width: 18
            height: 14
            radius: 7
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.zoom = Math.max(0, Math.min(1, (m.x - 9) / (width - 18))) }
            onPositionChanged: function(m) {
                if (pressed) root.zoom = Math.max(0, Math.min(1, (m.x - 9) / (width - 18)))
            }
        }
    }

    // Zoom in (+)
    Item {
        x: 178
        y: 16
        width: 20
        height: 20

        Rectangle {
            x: 5.5
            y: 9.5
            width: 9
            height: 1
            color: root.dark ? "#999898" : "#838383"
        }
        Rectangle {
            x: 9.5
            y: 5.5
            width: 1
            height: 9
            color: root.dark ? "#999898" : "#838383"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.zoom = Math.min(1.0, root.zoom + 0.1)
        }
    }

    // Effects 5-petal star button
    Item {
        x: 202
        y: 16
        width: 20
        height: 20

        Canvas {
            id: starIcon
            anchors.centerIn: parent
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#999898" : "#838383"
                ctx.lineWidth = 1.0
                ctx.lineJoin = "round"
                var cx = 7.0, cy = 7.2, rOuter = 5.8, rInner = 2.5
                ctx.beginPath()
                for (var i = 0; i < 10; i++) {
                    var a = -Math.PI / 2 + i * Math.PI / 5
                    var r = (i % 2 === 0) ? rOuter : rInner
                    var px = cx + r * Math.cos(a)
                    var py = cy + r * Math.sin(a)
                    if (i === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.closePath()
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { starIcon.requestPaint() } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.effectsRequested()
        }
    }
}
