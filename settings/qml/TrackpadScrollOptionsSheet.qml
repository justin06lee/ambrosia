// macOS 27.3 System Settings ▸ Accessibility ▸ Pointer Control ▸ Trackpad Options sheet.
// Pixel-matched against macOS 27.3 PointerControl (336×156 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 336
    implicitHeight: 156
    width: implicitWidth
    height: implicitHeight

    property int scrollSpeed: 2 // 0..7
    property bool scrollingEnabled: true
    property string inertiaMode: "with inertia"

    signal canceled()
    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color chkTextColor: dark ? "#dedddd" : "#272727"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFilled: dark ? "#565454" : "#c5c5c5"
    readonly property color trackUnfilled: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color chkCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkUncheckedFill: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 21.5
        y: 21
        text: "Scrolling speed:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Slider track (x:126.5 y:24 w:185.5 h:6) + 8 tick marks + white pill knob
    Item {
        id: sliderItem
        x: 126.5
        y: 16
        width: 185.5
        height: 22

        readonly property var tickXs: [10.25, 33.75, 57.25, 80.75, 104.75, 128.25, 151.75, 175.25]
        readonly property real knobCenterX: tickXs[Math.max(0, Math.min(7, root.scrollSpeed))]

        Rectangle {
            x: 0
            y: 8
            width: parent.width
            height: 6
            radius: 3
            color: root.trackUnfilled
        }

        Rectangle {
            x: 0
            y: 8
            width: sliderItem.knobCenterX
            height: 6
            radius: 3
            color: root.trackFilled
        }

        // 8 tick dots below track (y = 18 -> abs y = 34)
        Repeater {
            model: sliderItem.tickXs
            Rectangle {
                required property real modelData
                x: modelData - 0.75
                y: 17.5
                width: 1.5
                height: 2.5
                radius: 0.75
                color: root.tickColor
            }
        }

        // White pill thumb (20×16, radius 8)
        Rectangle {
            x: sliderItem.knobCenterX - 10
            y: 3
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.color: root.dark ? "transparent" : "#d6d6d6"
            border.width: root.dark ? 0 : 0.5
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                var best = 0
                var bestDist = 1e9
                for (var i = 0; i < sliderItem.tickXs.length; i++) {
                    var d = Math.abs(mx - sliderItem.tickXs[i])
                    if (d < bestDist) { bestDist = d; best = i }
                }
                root.scrollSpeed = best
            }
            onPressed: function(e) { updateFromX(e.x) }
            onPositionChanged: function(e) { if (pressed) updateFromX(e.x) }
        }
    }

    Text {
        x: 122.5
        y: 37.5
        text: "Slow"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Text {
        x: 293.5
        y: 37.5
        text: "Fast"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // Checkbox (x:21.5 y:77 w:16 h:16)
    Rectangle {
        x: 21.5
        y: 77
        width: 16
        height: 16
        radius: 4
        color: root.scrollingEnabled ? root.chkCheckedFill : root.chkUncheckedFill

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            visible: root.scrollingEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 4.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chkCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.scrollingEnabled = !root.scrollingEnabled
        }
    }

    Text {
        x: 43.5
        y: 77
        text: "Scrolling"
        color: root.chkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Popup button "with inertia" (x:104.5 y:73 w:134.5 h:24)
    Rectangle {
        x: 104.5
        y: 73
        width: 134.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.inertiaMode
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 20
            y: 4
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.2)
                ctx.lineTo(7.0, 2.7)
                ctx.lineTo(10.5, 6.2)
                ctx.moveTo(3.5, 9.8)
                ctx.lineTo(7.0, 13.3)
                ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.inertiaMode = (root.inertiaMode === "with inertia" ? "without inertia" : "with inertia")
        }
    }

    // Cancel (x:172 y:113 w:66 h:24)
    Rectangle {
        x: 172
        y: 113
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK (x:250 y:113 w:66 h:24)
    Rectangle {
        x: 250
        y: 113
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
