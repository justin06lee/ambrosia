// QuartzTrackBallPane.qml — Quartz Composer Trackball inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCTrackBallUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property real sensibility: 0.5
    property bool autorotation: false
    property real inertia: 0.44411765
    property real friction: 0.5

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color winSep: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color trackFilled: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickDot: dark ? "#545353" : "#c5c5c5"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"

    component TickedSlider: Item {
        id: sld
        property real value: 0.5
        signal moved(real v)
        height: 18

        readonly property real knobW: 10
        readonly property real knobX: Math.round(value * (width - knobW) * 2) / 2

        // Track (y=7, h=4, r=2)
        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.trackEmpty
        }
        Rectangle {
            x: 0; y: 7; width: Math.max(4, sld.knobX + sld.knobW / 2); height: 4; radius: 2
            color: root.trackFilled
        }

        // Endpoint tick dots below track (y=13.5, x=4.5 and width-5.5)
        Rectangle {
            x: 4.5; y: 13.5; width: 1.5; height: 1.5; radius: 0.75
            color: root.tickDot
        }
        Rectangle {
            x: parent.width - 5.5; y: 13.5; width: 1.5; height: 1.5; radius: 0.75
            color: root.tickDot
        }

        // Vertical pill knob (10x18, r=5)
        Rectangle {
            x: sld.knobX; y: 0; width: sld.knobW; height: 18; radius: 5
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                const v = Math.max(0, Math.min(1, (mx - sld.knobW / 2) / (sld.width - sld.knobW)))
                sld.moved(v)
            }
            onPressed: function(e) { updateFromX(e.x) }
            onPositionChanged: function(e) { if (pressed) updateFromX(e.x) }
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Tracking Sensibility
    Text {
        x: 19; y: 20
        text: "Tracking Sensibility:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    TickedSlider {
        x: 140; y: 23; width: 140
        value: root.sensibility
        onMoved: function(v) { root.sensibility = v }
    }
    Text {
        x: 130; y: 42; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "0.0"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }
    Text {
        x: 194; y: 42; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "0.5"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }
    Text {
        x: 257; y: 42; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "1.0"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }

    // Divider (12, 60.5, 276x1)
    Rectangle { x: 12; y: 60.5; width: 276; height: 1; color: root.winSep }

    // Enable Autorotation checkbox (17, 81)
    Item {
        x: 17; y: 81; width: 145; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.autorotation ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: autoChk
                anchors.fill: parent
                visible: root.autorotation
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { autoChk.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 9.9)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 1
            text: "Enable Autorotation"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.autorotation = !root.autorotation
        }
    }

    // Inertia slider
    Text {
        x: 48; y: 107
        text: "Inertia:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    TickedSlider {
        x: 100; y: 110; width: 180
        value: root.inertia
        onMoved: function(v) { root.inertia = v }
    }
    Text {
        x: 90; y: 129; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "min"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }
    Text {
        x: 257; y: 129; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "max"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }

    // Friction slider
    Text {
        x: 48; y: 150
        text: "Friction:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    TickedSlider {
        x: 100; y: 153; width: 180
        value: root.friction
        onMoved: function(v) { root.friction = v }
    }
    Text {
        x: 90; y: 172; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "none"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }
    Text {
        x: 257; y: 172; width: 31
        horizontalAlignment: Text.AlignHCenter
        text: "max"
        font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium
        color: root.labelBold
    }
}
