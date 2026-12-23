// Screen Recording & Capture Mode Bar (macOS 27.3 CommandShift5-view-1269x21)
// 1269x21 pt ⇧⌘5 control strip: 3-way screenshot capture segmented control,
// 3-way screen recording segmented control, and "Save to: Desktop" pill.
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
    property int captureIndex: 0   // 0=screen, 1=window, 2=selection
    property int recordIndex: 0    // 0=screen, 1=window, 2=selection
    property string saveDestination: "Desktop"

    signal captureModeSelected(int index)
    signal recordModeSelected(int index)
    signal destinationClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillColor: dark ? "#353333" : "#ebebeb"
    readonly property color activeSegColor: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color dividerColor: dark ? "#646363" : "#b4b4b4"
    readonly property color iconColor: dark ? "#e0e0e0" : "#242424"
    readonly property color activeIconColor: dark ? "#e3e2e2" : "#212121"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"

    onDarkChanged: iconsCanvas.requestPaint()
    onCaptureIndexChanged: iconsCanvas.requestPaint()
    onRecordIndexChanged: iconsCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Group 1: Screenshot capture 3-segment pill (x=0, w=94.5, h=24 clipped at 21, r=5)
    Rectangle {
        x: 0; y: 0; width: 94.5; height: 24; radius: 5
        color: root.pillColor

        Rectangle {
            x: root.captureIndex * 31.5; y: 0; width: 31.5; height: 24; radius: 5
            color: root.activeSegColor
        }

        // Divider between unselected segments (x=63 when index=0)
        Rectangle {
            visible: root.captureIndex === 0
            x: 63; y: 5.5; width: 1; height: 13
            color: root.dividerColor
        }
        Rectangle {
            visible: root.captureIndex === 2
            x: 31.5; y: 5.5; width: 1; height: 13
            color: root.dividerColor
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 3
                MouseArea {
                    required property int index
                    width: 31.5; height: 21
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { root.captureIndex = index; root.captureModeSelected(index) }
                }
            }
        }
    }

    // Group 2: Screen recording 3-segment pill (x=102.5, w=94.5, h=24 clipped at 21, r=5)
    Rectangle {
        x: 102.5; y: 0; width: 94.5; height: 24; radius: 5
        color: root.pillColor

        Rectangle {
            x: root.recordIndex * 31.5; y: 0; width: 31.5; height: 24; radius: 5
            color: root.activeSegColor
        }

        Rectangle {
            visible: root.recordIndex === 0
            x: 63; y: 5.5; width: 1; height: 13
            color: root.dividerColor
        }
        Rectangle {
            visible: root.recordIndex === 2
            x: 31.5; y: 5.5; width: 1; height: 13
            color: root.dividerColor
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 3
                MouseArea {
                    required property int index
                    width: 31.5; height: 21
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { root.recordIndex = index; root.recordModeSelected(index) }
                }
            }
        }
    }

    // Crisp vector icons for both 3-segment groups
    Canvas {
        id: iconsCanvas
        x: 0; y: 0; width: 205; height: 21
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

            function drawScreen(ox, oy, col, badgeRec, bg) {
                ctx.strokeStyle = col; ctx.fillStyle = col; ctx.lineWidth = 1.25
                roundRectPath(ox, oy, 16, 12, 2.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(ox + 0.25, oy + 2.5); ctx.lineTo(ox + 15.75, oy + 2.5); ctx.stroke()
                ctx.fillRect(ox + 3.25, oy + 8.75, 9.5, 1.5)
                if (badgeRec) {
                    var cx = ox + 15.5, cy = oy + 11.0
                    ctx.fillStyle = bg
                    ctx.beginPath(); ctx.arc(cx, cy, 4.3, 0, Math.PI * 2); ctx.fill()
                    ctx.strokeStyle = col; ctx.lineWidth = 1.0
                    ctx.beginPath(); ctx.arc(cx, cy, 3.6, 0, Math.PI * 2); ctx.stroke()
                    ctx.fillStyle = col
                    ctx.beginPath(); ctx.arc(cx, cy, 2.2, 0, Math.PI * 2); ctx.fill()
                }
            }

            function drawWindow(ox, oy, col, badgePtr, bg) {
                ctx.strokeStyle = col; ctx.fillStyle = col; ctx.lineWidth = 1.25
                roundRectPath(ox, oy, 16, 12, 2.2); ctx.stroke()
                ctx.fillRect(ox + 2.5, oy + 2.25, 1.1, 1.1)
                ctx.fillRect(ox + 4.5, oy + 2.25, 1.1, 1.1)
                ctx.fillRect(ox + 6.5, oy + 2.25, 1.1, 1.1)
                if (badgePtr) {
                    ctx.fillStyle = bg
                    ctx.fillRect(ox + 11, oy + 7, 7, 7)
                    ctx.fillStyle = col
                    ctx.beginPath()
                    ctx.moveTo(ox + 12.5, oy + 7.5)
                    ctx.lineTo(ox + 12.5, oy + 14.5)
                    ctx.lineTo(ox + 14.7, oy + 12.6)
                    ctx.lineTo(ox + 16.5, oy + 14.8)
                    ctx.lineTo(ox + 17.5, oy + 14.0)
                    ctx.lineTo(ox + 15.8, oy + 11.9)
                    ctx.lineTo(ox + 18.0, oy + 11.6)
                    ctx.closePath()
                    ctx.fill()
                }
            }

            function drawSelection(ox, oy, col, badgeRec, bg) {
                ctx.strokeStyle = col; ctx.lineWidth = 1.25
                ctx.setLineDash([2.8, 1.8])
                roundRectPath(ox, oy, 16, 12, 1.8); ctx.stroke()
                ctx.setLineDash([])
                if (badgeRec) {
                    var cx = ox + 15.5, cy = oy + 11.0
                    ctx.fillStyle = bg
                    ctx.beginPath(); ctx.arc(cx, cy, 4.3, 0, Math.PI * 2); ctx.fill()
                    ctx.strokeStyle = col; ctx.lineWidth = 1.0
                    ctx.beginPath(); ctx.arc(cx, cy, 3.6, 0, Math.PI * 2); ctx.stroke()
                    ctx.fillStyle = col
                    ctx.beginPath(); ctx.arc(cx, cy, 2.2, 0, Math.PI * 2); ctx.fill()
                }
            }

            // Capture group icons
            drawScreen(7.75, 6.0, root.captureIndex === 0 ? root.activeIconColor : root.iconColor, false, root.pillColor)
            drawWindow(39.25, 6.0, root.captureIndex === 1 ? root.activeIconColor : root.iconColor, false, root.pillColor)
            drawSelection(70.75, 6.0, root.captureIndex === 2 ? root.activeIconColor : root.iconColor, false, root.pillColor)

            // Record group icons
            drawScreen(110.75, 6.0, root.recordIndex === 0 ? root.activeIconColor : root.iconColor, true, root.recordIndex === 0 ? root.activeSegColor : root.pillColor)
            drawWindow(141.75, 6.0, root.recordIndex === 1 ? root.activeIconColor : root.iconColor, true, root.recordIndex === 1 ? root.activeSegColor : root.pillColor)
            drawSelection(173.25, 6.0, root.recordIndex === 2 ? root.activeIconColor : root.iconColor, true, root.recordIndex === 2 ? root.activeSegColor : root.pillColor)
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

    // Destination pill ("Desktop")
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
