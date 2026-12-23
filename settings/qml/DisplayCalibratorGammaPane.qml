import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real gammaValue: 1.8 // slider range 1.0..2.6 -> midpoint 1.8
    property bool useNativeGamma: false

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFilled: dark ? "#565454" : "#c5c5c5"
    readonly property color trackRest: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    readonly property real normVal: Math.max(0.0, Math.min(1.0, (gammaValue - 1.0) / 1.6))

    width: 420
    height: 333
    implicitWidth: 420
    implicitHeight: 333

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Intro paragraph (18, 20, 216x98, 11pt, 14pt line height)
    Text {
        x: 20
        y: 20
        width: 212
        text: "Select your desired gamma setting for this display. This will adjust the overall contrast of the display.  Watch the picture on the right to see the effect of the different options.  In most cases, it is best to use the Mac Standard gamma of 2.2."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.WordWrap
        color: root.primaryInk
    }

    // Upper preset labels: Linear (23.5, 163), Standard (169, 163)
    Text {
        x: 25.5
        y: 163
        text: "Linear"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.ctrlInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.gammaValue = 1.0
        }
    }

    Text {
        x: 171
        y: 163
        text: "Standard"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.ctrlInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.gammaValue = 2.2
        }
    }

    // 9-tick slider (34, 185, 220x16)
    Item {
        id: sliderArea
        x: 34
        y: 185
        width: 220
        height: 17

        readonly property real knobW: 20
        readonly property real knobX: root.normVal * (width - knobW)

        // Track background (y=5 inside sliderArea -> y=190 global, h=6)
        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 6
            radius: 3
            color: root.trackRest
        }

        // Track filled left segment
        Rectangle {
            x: 0
            y: 5
            width: Math.max(6, sliderArea.knobX + sliderArea.knobW * 0.5)
            height: 6
            radius: 3
            color: root.trackFilled
        }

        // 9 tick dots at x = 9.75 + i*25 (global 43.75..243.75), y = 14 (global 199)
        Repeater {
            model: 9
            Rectangle {
                x: 9.75 + index * 25.0 - 1.0
                y: 14
                width: 2
                height: 2
                radius: 1
                color: root.tickColor
            }
        }

        // Pure white macOS 27.3 slider pill knob (20x16 r=8)
        Rectangle {
            x: sliderArea.knobX
            y: 0
            width: sliderArea.knobW
            height: 16
            radius: 8
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var t = Math.max(0.0, Math.min(1.0, (mx - sliderArea.knobW * 0.5) / (sliderArea.width - sliderArea.knobW)))
                root.gammaValue = 1.0 + t * 1.6
            }
            onPressed: function(e) { updateFromX(e.x) }
            onPositionChanged: function(e) { if (pressed) updateFromX(e.x) }
        }
    }

    // Lower preset labels: 1.0 (32.5, 209), 1.8 (134.5, 209), 2.2 (184.5, 209)
    Text {
        x: 34.5
        y: 209
        text: "1.0"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.ctrlInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.gammaValue = 1.0
        }
    }

    Text {
        x: 136.5
        y: 209
        text: "1.8"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.ctrlInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.gammaValue = 1.8
        }
    }

    Text {
        x: 186.5
        y: 209
        text: "2.2"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.ctrlInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.gammaValue = 2.2
        }
    }

    // Use native gamma checkbox (20, 247, 134x16, 13pt)
    Item {
        x: 20
        y: 247
        width: 134
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.useNativeGamma ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: root.useNativeGamma
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use native gamma"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.useNativeGamma = !root.useNativeGamma
        }
    }

    // Target Gamma readout (18, 277, 384x14, align right, 11pt)
    Text {
        x: 18
        y: 277
        width: 382
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Target Gamma = %.2f" : ("Target Gamma = " + root.gammaValue.toFixed(2))
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    // Footer instruction (18, 299, 384x14, align right, 11pt)
    Text {
        x: 18
        y: 299
        width: 382
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "After you have done this step, click the Continue button."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }
}
