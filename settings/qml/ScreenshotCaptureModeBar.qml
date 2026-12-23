// Screenshot Capture Mode Bar (macOS 27.3 CommandShift4-view-1269x21)
// 1269x21 pt screenshot control strip: entire screen button, 2-way window/selection
// segmented control, and "Save to: Desktop" destination pill.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 1269
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int captureMode: 1 // 0=screen, 1=window, 2=selection
    property string saveDestination: "Desktop"

    signal modeSelected(int mode)
    signal destinationClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillColor: dark ? "#353333" : "#ebebeb"
    readonly property color activeSegColor: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color iconColor: dark ? "#e0e0e0" : "#242424"
    readonly property color activeIconColor: dark ? "#e5e5e5" : "#1f1f1f"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"

    onDarkChanged: iconsCanvas.requestPaint()
    onCaptureModeChanged: iconsCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left button: Entire Screen (x=0, y=0, w=70, h=24 clipped at 21, r=5)
    Rectangle {
        x: 0; y: 0; width: 70; height: 24; radius: 5
        color: root.captureMode === 0 ? root.activeSegColor : root.pillColor
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.captureMode = 0; root.modeSelected(0) }
        }
    }

    // Second pill: 2-segment Window / Selection (x=78, y=0, w=63, h=24 clipped at 21, r=5)
    Rectangle {
        x: 78; y: 0; width: 63; height: 24; radius: 5
        color: root.pillColor

        // Active segment highlight
        Rectangle {
            visible: root.captureMode === 1 || root.captureMode === 2
            x: root.captureMode === 1 ? 0 : 31.5
            y: 0; width: 31.5; height: 24; radius: 5
            color: root.activeSegColor
        }

        Row {
            anchors.fill: parent
            MouseArea {
                width: 31.5; height: 21
                cursorShape: Qt.PointingHandCursor
                onClicked: { root.captureMode = 1; root.modeSelected(1) }
            }
            MouseArea {
                width: 31.5; height: 21
                cursorShape: Qt.PointingHandCursor
                onClicked: { root.captureMode = 2; root.modeSelected(2) }
            }
        }
    }

    // Crisp vector capture glyphs
    Canvas {
        id: iconsCanvas
        x: 0; y: 0; width: 150; height: 21
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            function roundRectPath(x, y, w, h, r) {
                ctx.beginPath()
                ctx.moveTo(x + r, y)
                ctx.lineTo(x + w - r, y)
                ctx.quadraticCurveTo(x + w, y, x + w, y + r)
                ctx.lineTo(x + w, y + h - r)
                ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
                ctx.lineTo(x + r, y + h)
                ctx.quadraticCurveTo(x, y + h, x, y + h - r)
                ctx.lineTo(x, y + r)
                ctx.quadraticCurveTo(x, y, x + r, y)
                ctx.closePath()
            }

            // 1. Entire Screen icon (x=27.25, y=5.75, w=16, h=12, r=2)
            var c0 = root.captureMode === 0 ? root.activeIconColor : root.iconColor
            ctx.strokeStyle = c0
            ctx.fillStyle = c0
            ctx.lineWidth = 1.25
            roundRectPath(27.25, 5.75, 16, 12, 2.2)
            ctx.stroke()
            // Top menu bar line
            ctx.beginPath()
            ctx.moveTo(27.5, 8.25)
            ctx.lineTo(43.0, 8.25)
            ctx.stroke()
            // Bottom dock bar
            ctx.fillRect(30.5, 14.5, 9.5, 1.5)

            // 2. Window icon (x=85.75, y=6.0, w=16, h=12, r=2)
            var c1 = root.captureMode === 1 ? root.activeIconColor : root.iconColor
            ctx.strokeStyle = c1
            ctx.fillStyle = c1
            ctx.lineWidth = 1.25
            roundRectPath(85.75, 6.0, 16, 12, 2.2)
            ctx.stroke()
            // Three window traffic-light dots
            ctx.fillRect(88.25, 8.25, 1.1, 1.1)
            ctx.fillRect(90.25, 8.25, 1.1, 1.1)
            ctx.fillRect(92.25, 8.25, 1.1, 1.1)

            // 3. Dashed Selection icon (x=117.25, y=6.0, w=16, h=12)
            var c2 = root.captureMode === 2 ? root.activeIconColor : root.iconColor
            ctx.strokeStyle = c2
            ctx.lineWidth = 1.25
            ctx.setLineDash([2.8, 1.8])
            roundRectPath(117.25, 6.0, 16, 12, 1.8)
            ctx.stroke()
            ctx.setLineDash([])
        }
    }

    // "Save to:" label
    Text {
        x: 1104.5
        y: 3.5
        text: "Save to:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Medium
    }

    // Destination pill ("Desktop", x=1167.5, y=0, w=81.5, h=24 clipped at 21, r=5)
    Rectangle {
        x: 1167.5; y: 0; width: 81.5; height: 24; radius: 5
        color: root.pillColor

        Text {
            x: 13
            y: 3
            text: root.saveDestination
            color: root.iconColor
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.destinationClicked()
        }
    }
}
