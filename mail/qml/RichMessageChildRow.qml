import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate MailUI.framework/RichMessageChildCellView.nib (556x157).
Item {
    id: root
    implicitWidth: 556
    implicitHeight: 157
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string senderText: "Sender"
    property string dateText: "Yesterday"
    property string snippetText: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Mauris mattis"
    property bool showBlocked: true
    property bool showHighPriority: true
    property bool showMuted: true
    property bool showRemindMe: true
    property bool showAttachment: true
    property bool showFlag: true
    property bool showVipStar: true
    property bool showExtension: true
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color iconMuted: dark ? "#9c9b9b" : "#7f7f7f"

    onDarkChanged: {
        blockedCanvas.requestPaint()
        childIcons.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Blocked sender circle-slash (x=20, y=6, 15x15)
    Canvas {
        id: blockedCanvas
        x: 20; y: 6; width: 15; height: 15
        visible: root.showBlocked
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconMuted.toString()
            ctx.lineWidth = 1.25
            ctx.beginPath(); ctx.arc(7.5, 7.5, 6.2, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(3.2, 3.2); ctx.lineTo(11.8, 11.8); ctx.stroke()
        }
    }

    Text {
        x: 38; y: 6; width: 120; height: 15
        text: root.senderText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 492; y: 6; width: 60; height: 15
        text: root.dateText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 20; y: 72.5; width: 340; height: 30
        text: root.snippetText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight; lineHeight: 15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    // Right status icon cluster: !!, muted bell, clock, paperclip, flag, star, puzzle (x=411.5..552.5)
    Canvas {
        id: childIcons
        x: 411; y: 78; width: 144; height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var c = root.iconMuted.toString()
            ctx.fillStyle = c; ctx.strokeStyle = c; ctx.lineCap = "round"; ctx.lineJoin = "round"

            // 1. High-priority !! (local x=0.5..10.5)
            if (root.showHighPriority) {
                ctx.fillRect(2.5, 3.5, 1.5, 7.2)
                ctx.fillRect(2.5, 12.3, 1.5, 1.6)
                ctx.fillRect(6.7, 3.5, 1.5, 7.2)
                ctx.fillRect(6.7, 12.3, 1.5, 1.6)
            }

            // 2. Muted bell (local x=16..31)
            if (root.showMuted) {
                ctx.beginPath()
                ctx.moveTo(19.5, 12.7); ctx.lineTo(27.7, 12.7)
                ctx.lineTo(26.7, 10.1); ctx.lineTo(26.7, 6.7)
                ctx.arc(23.6, 6.7, 3.1, 0, Math.PI, true)
                ctx.lineTo(20.5, 10.1); ctx.closePath(); ctx.fill()
                ctx.beginPath(); ctx.arc(23.6, 14.1, 1.3, 0, Math.PI * 2); ctx.fill()
                ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(17.5, 2.7); ctx.lineTo(29.5, 14.7); ctx.stroke()
            }

            // 3. Clock (local x=37..52)
            if (root.showRemindMe) {
                ctx.lineWidth = 1.25
                ctx.beginPath(); ctx.arc(44.5, 9.5, 5.8, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(44.5, 6.0); ctx.lineTo(44.5, 9.7); ctx.lineTo(47.3, 11.1); ctx.stroke()
            }

            // 4. Paperclip (local x=58..73)
            if (root.showAttachment) {
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.moveTo(62.7, 11.7); ctx.lineTo(68.5, 5.9)
                ctx.arc(66.9, 4.3, 2.2, 0.25 * Math.PI, -0.75 * Math.PI, true)
                ctx.lineTo(60.3, 10.9)
                ctx.arc(62.3, 12.9, 2.8, 0.75 * Math.PI, -0.25 * Math.PI, true)
                ctx.lineTo(68.7, 6.5)
                ctx.stroke()
            }

            // 5. Flag (local x=79..94)
            if (root.showFlag) {
                ctx.lineWidth = 1.3
                ctx.beginPath(); ctx.moveTo(81.7, 3.5); ctx.lineTo(81.7, 15.1); ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(82.0, 3.7)
                ctx.quadraticCurveTo(85.3, 2.7, 87.7, 4.0)
                ctx.quadraticCurveTo(89.9, 5.0, 92.1, 3.9)
                ctx.lineTo(92.1, 10.1)
                ctx.quadraticCurveTo(89.9, 11.2, 87.7, 10.2)
                ctx.quadraticCurveTo(85.3, 8.9, 82.0, 9.9)
                ctx.closePath(); ctx.fill()
            }

            // 6. VIP star (local x=100..117)
            if (root.showVipStar) {
                ctx.beginPath()
                var cx = 108.5, cy = 9.0, rOut = 7.0, rIn = 3.0
                for (var i = 0; i < 10; i++) {
                    var a = -Math.PI / 2 + i * Math.PI / 5
                    var r = (i % 2 === 0) ? rOut : rIn
                    var px = cx + Math.cos(a) * r
                    var py = cy + Math.sin(a) * r
                    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                }
                ctx.closePath(); ctx.fill()
            }

            // 7. Extension puzzle piece (local x=122.5..141.5)
            if (root.showExtension) {
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(125.0, 4.5)
                ctx.lineTo(135.5, 4.5)
                ctx.lineTo(135.5, 7.5)
                ctx.arc(137.5, 9.3, 2.0, -Math.PI * 0.6, Math.PI * 0.6, false)
                ctx.lineTo(135.5, 14.3)
                ctx.lineTo(125.0, 14.3)
                ctx.lineTo(125.0, 11.1)
                ctx.arc(126.6, 9.3, 1.8, Math.PI * 0.55, -Math.PI * 0.55, true)
                ctx.closePath(); ctx.stroke()
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
