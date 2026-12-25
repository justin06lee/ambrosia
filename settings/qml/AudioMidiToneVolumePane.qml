// macOS 27 Audio MIDI Setup Audio preferences tab pane (MainMenu-Audio_t0i1-455x140).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 455
    implicitHeight: 140

    property bool dark: Theme.dark
    property bool isDark: dark
    property real testToneVolume: 0.601
    property bool allowSeparateLayouts: false

    signal volumeChanged(real value)
    signal separateLayoutsToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 21
        width: 415
        horizontalAlignment: Text.AlignHCenter
        text: "Speaker configuration test tone volume"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.NativeRendering
    }

    // Low volume speaker icon
    Canvas {
        id: lowSpk
        x: 22
        y: 44
        width: 18
        height: 18
        property bool dk: root.isDark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = dk ? "#9c9b9b" : "#7f7f7f"
            ctx.strokeStyle = dk ? "#9c9b9b" : "#7f7f7f"
            ctx.beginPath()
            ctx.moveTo(3, 7); ctx.lineTo(6, 7); ctx.lineTo(10, 3.8); ctx.lineTo(10, 14.2); ctx.lineTo(6, 11); ctx.lineTo(3, 11)
            ctx.closePath(); ctx.fill()
            ctx.lineWidth = 1.25; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(10.5, 9, 3.0, -0.7, 0.7)
            ctx.stroke()
        }
    }

    // Slider track + knob + 10 ticks
    Item {
        id: sliderArea
        x: 49.5
        y: 44
        width: 356
        height: 22

        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 6
            radius: 3
            color: root.isDark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.testToneVolume + 10))
                height: 6
                radius: 3
                color: root.isDark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 10
            Rectangle {
                required property int index
                x: 9.0 + index * 37.333
                y: 16.25
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.isDark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.testToneVolume
            y: 2.5
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.isDark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateVal(mx) {
                var v = Math.max(0, Math.min(1, (mx - 10) / (parent.width - 20)))
                root.testToneVolume = v
                root.volumeChanged(v)
            }
            onPressed: function(mouse) { updateVal(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateVal(mouse.x) }
        }
    }

    // High volume speaker icon
    Canvas {
        id: highSpk
        x: 414
        y: 44
        width: 22
        height: 18
        property bool dk: root.isDark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = dk ? "#9c9b9b" : "#7f7f7f"
            ctx.strokeStyle = dk ? "#9c9b9b" : "#7f7f7f"
            ctx.beginPath()
            ctx.moveTo(2, 7); ctx.lineTo(5, 7); ctx.lineTo(9, 3.8); ctx.lineTo(9, 14.2); ctx.lineTo(5, 11); ctx.lineTo(2, 11)
            ctx.closePath(); ctx.fill()
            ctx.lineWidth = 1.25; ctx.lineCap = "round"
            ctx.beginPath(); ctx.arc(9.5, 9, 2.8, -0.7, 0.7); ctx.stroke()
            ctx.beginPath(); ctx.arc(9.5, 9, 5.4, -0.75, 0.75); ctx.stroke()
            ctx.beginPath(); ctx.arc(9.5, 9, 8.0, -0.8, 0.8); ctx.stroke()
        }
    }

    Item {
        x: 20
        y: 82
        width: 415
        height: 18

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.allowSeparateLayouts
                   ? (root.isDark ? "#484848" : "#e2e2e2")
                   : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: sepTick
                anchors.fill: parent
                visible: root.allowSeparateLayouts
                property bool dk: root.isDark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: "Allow separate configuration of stereo and multichannel layouts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.allowSeparateLayouts = !root.allowSeparateLayouts
                root.separateLayoutsToggled(root.allowSeparateLayouts)
            }
        }
    }
}
