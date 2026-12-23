import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expertMode: false

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    width: 420
    height: 333
    implicitWidth: 420
    implicitHeight: 333

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Heading (18, 20, 384x16, 13pt)
    Text {
        x: 20
        y: 20
        width: 380
        text: "Welcome to the Apple Display Calibrator Assistant!"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
    }

    // Intro paragraph (18, 54, 384x56, 11pt, 14pt line height)
    Text {
        x: 20
        y: 54
        width: 380
        text: "This assistant will help you calibrate your display and create a custom ColorSync profile.  With a properly calibrated display, the system and other software that uses ColorSync can better display images in their intended colors."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.WordWrap
        color: root.primaryInk
    }

    // Steps block (43, 118, 359x126, 11pt, 14pt line height)
    Text {
        x: 45
        y: 118
        width: 355
        text: "Display calibration involves several steps:\n(some steps may be skipped on some displays)\n\n• Adjust the display's brightness and contrast\n• Determine the display's native luminance \n   response curve\n• Choose a desired response curve gamma\n• Choose a desired white point (warmth or\n   coolness of white)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.WordWrap
        color: root.primaryInk
    }

    // Expert Mode checkbox (20, 269, 380x16, 11pt)
    Item {
        x: 20
        y: 269
        width: 380
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.expertMode ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: root.expertMode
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
            y: 1
            text: "Expert Mode - This turns on extra options."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expertMode = !root.expertMode
        }
    }

    // Bottom right instruction (18, 299, 384x14, align right, 11pt)
    Text {
        x: 18
        y: 299
        width: 382
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Click the Continue button below to begin."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }
}
