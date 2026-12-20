// macOS 27.3 Golden Gate Automator Watch Me Do pane — pixel-matched to
// Watch Me Do main-view-566x157 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 566
    implicitHeight: 157
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var events: []
    property int selectedIndex: -1
    property string applicationName: ""
    property string userActionName: ""
    property int timeoutSeconds: 0
    property real playbackSpeed: 0.5 // 0..1 across 5 ticks (.1x .. 1x .. 10x)

    onDkChanged: {
        stepCanvas.requestPaint()
        sliderCanvas.requestPaint()
    }
    onPlaybackSpeedChanged: sliderCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Left Events zebra table (10, 10, 341x137)
    Rectangle {
        id: eventsTable
        x: 10
        y: 10
        width: 341
        height: 137
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e9e9e9"
        clip: true

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Rectangle {
                x: 24
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#454545" : "#e5e5e5"
            }

            Rectangle {
                visible: !root.dk
                x: 338
                y: 6
                width: 1
                height: 16
                color: "#e5e5e5"
            }

            Text {
                x: 30.5
                y: 8.5
                text: "Events"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#e5e5e5" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#3d3d3d" : "#e5e5e5"
        }

        Rectangle {
            visible: root.dk
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: "#323232"
        }

        Item {
            id: tableBody
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 6
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : 18.5 + (index - 1) * 19
                    width: tableBody.width
                    height: index === 0 ? 18.5 : 19
                    color: (root.selectedIndex === index && index < root.events.length)
                        ? Theme.accent
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#2c2c2c" : "#f4f5f5"))

                    Text {
                        visible: index < root.events.length
                        x: 30.5
                        width: tableBody.width - 36
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.events.length ? String(root.events[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#e5e5e5" : "#262626")
                        elide: Text.ElideRight
                        renderType: Text.QtRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.events.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Application row
    Text {
        x: 355
        y: 11
        width: 71
        horizontalAlignment: Text.AlignRight
        text: "Application"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
    Text {
        x: 438.5
        y: 11
        text: root.applicationName
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    // User Action row
    Text {
        x: 355
        y: 29
        width: 71
        horizontalAlignment: Text.AlignRight
        text: "User Action"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
    Text {
        x: 438.5
        y: 29
        text: root.userActionName
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    // Timeout row
    Text {
        x: 355
        y: 47
        width: 71
        horizontalAlignment: Text.AlignRight
        text: "Timeout"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 437.5
        y: 41
        width: 38
        height: 24
        radius: 6
        color: root.dk ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: String(root.timeoutSeconds)
            onTextEdited: {
                var n = parseInt(text, 10)
                if (!isNaN(n) && n >= 0) root.timeoutSeconds = n
            }
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
    }

    // Stepper control
    Item {
        x: 476.5
        y: 43
        width: 17
        height: 20

        Canvas {
            id: stepCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = root.dk ? "#302f2f" : "#f7f7f7"
                ctx.beginPath()
                ctx.roundedRect(0, 0, 17, 20, 5, 5)
                ctx.fill()
                // Center 1pt divider at y=9.5
                ctx.fillStyle = root.dk ? "#525151" : "#dddddd"
                ctx.fillRect(0, 9.5, 17, 1)
                // Up & down chevrons
                ctx.strokeStyle = root.dk ? "#adacac" : "#8e8e8e"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 6.2)
                ctx.lineTo(8.5, 3.3)
                ctx.lineTo(11.4, 6.2)
                ctx.moveTo(5.6, 13.8)
                ctx.lineTo(8.5, 16.7)
                ctx.lineTo(11.4, 13.8)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 17; height: 10
            onClicked: root.timeoutSeconds = root.timeoutSeconds + 1
        }
        MouseArea {
            x: 0; y: 10; width: 17; height: 10
            onClicked: if (root.timeoutSeconds > 0) root.timeoutSeconds = root.timeoutSeconds - 1
        }
    }

    Text {
        x: 499.5
        y: 47
        text: "seconds"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    // Playback Speed row
    Text {
        x: 361.5
        y: 81
        text: "Playback Speed:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    // Slider with 5 tick dots and vertical pill knob
    Item {
        x: 456
        y: 75
        width: 90
        height: 24

        Canvas {
            id: sliderCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                // Unfilled full track
                ctx.fillStyle = root.dk ? "#403f3f" : "#ebebeb"
                ctx.beginPath()
                ctx.roundedRect(0, 10, 90, 4, 2, 2)
                ctx.fill()
                // Filled left half up to knob center
                var kcx = 5 + root.playbackSpeed * 80
                ctx.fillStyle = root.dk ? "#626161" : "#d0d0d0"
                ctx.beginPath()
                ctx.roundedRect(0, 10, kcx, 4, 2, 2)
                ctx.fill()
                // 5 tick dots
                ctx.fillStyle = root.dk ? "#666666" : "#c9c9c9"
                var ticks = [5, 25, 45, 65, 85]
                for (var i = 0; i < ticks.length; i++) {
                    ctx.beginPath()
                    ctx.arc(ticks[i], 18, 1, 0, Math.PI * 2)
                    ctx.fill()
                }
                // Knob pill centered at x = 5 + playbackSpeed * 80
                var kx = 5 + root.playbackSpeed * 80 - 5
                ctx.fillStyle = "#ffffff"
                ctx.beginPath()
                ctx.roundedRect(kx, 3, 10, 18, 5, 5)
                ctx.fill()
                if (!root.dk) {
                    ctx.strokeStyle = "#d4d4d4"
                    ctx.lineWidth = 0.5
                    ctx.stroke()
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(mouse) {
                root.playbackSpeed = Math.max(0, Math.min(1, (mouse.x - 5) / 80))
            }
            onPositionChanged: function(mouse) {
                if (pressed) root.playbackSpeed = Math.max(0, Math.min(1, (mouse.x - 5) / 80))
            }
        }
    }

    Text {
        x: 449.5
        y: 97.5
        text: ".1x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
    Text {
        x: 496
        y: 97.5
        text: "1x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
    Text {
        x: 537.5
        y: 97.5
        text: "10x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
}
