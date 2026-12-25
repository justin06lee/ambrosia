import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate MailUI.framework/RichMessageCellView.nib (731x145).
Item {
    id: root
    implicitWidth: 731
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string senderText: "Sender Field Where Sender Goes"
    property string mailboxText: "Mailbox"
    property string dateText: "Today"
    property string badgeText: "TO"
    property string subjectText: "Subject Field Where Subject Goes"
    property string sizeText: "Size"
    property string snippetText: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Mauris mattis, nisl et pulvinar vehicula, neque massa laoreet mi, id egestas magna turpis at tellus. Nam felis arcu, varius sed tristique at, luctus id turpis. Curabitur pellentesque eros at velit egestas molestie. Aenean vitae augue ut nisl hendrerit tempor. Nunc auctor egestas iaculis. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Aenean volutpat commodo nisl, vitae semper libero mattis at. Integer eget mauris ac risus sollicitudin mollis vitae id leo. Maecenas in urna ut tellus facilisis iaculis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos. Donec."
    property bool showVipStar: true
    property bool showUnreadDot: true
    property bool showReplied: true
    property bool showBlocked: true
    property bool showHighPriority: true
    property bool showMuted: true
    property bool showRemindMe: true
    property bool showAttachment: true
    property bool showFlag: true
    property bool showExtension: true
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color iconMuted: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color starInk: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color badgeBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color badgeInk: dark ? "#ffffff" : "#000000"

    onDarkChanged: {
        leftIcons.requestPaint()
        blockedCanvas.requestPaint()
        priorityCanvas.requestPaint()
        statusIcons.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left gutter: VIP star, unread dot, replied arrow
    Canvas {
        id: leftIcons
        x: 0; y: 0; width: 16; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // 5-point star centered around (7.25, 15.75)
            if (root.showVipStar) {
                ctx.fillStyle = root.starInk.toString()
                ctx.beginPath()
                var cx = 7.25, cy = 15.75, rOut = 7.0, rIn = 3.0
                for (var i = 0; i < 10; i++) {
                    var a = -Math.PI / 2 + i * Math.PI / 5
                    var r = (i % 2 === 0) ? rOut : rIn
                    var px = cx + Math.cos(a) * r
                    var py = cy + Math.sin(a) * r
                    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                }
                ctx.closePath(); ctx.fill()
            }
            // Unread dot at (7, 34.5), radius 5
            if (root.showUnreadDot) {
                ctx.fillStyle = root.iconMuted.toString()
                ctx.beginPath()
                ctx.arc(7.0, 34.5, 4.9, 0, Math.PI * 2)
                ctx.fill()
            }
            // Curved reply arrow around y=46..58
            if (root.showReplied) {
                ctx.fillStyle = root.iconMuted.toString()
                ctx.beginPath()
                ctx.moveTo(0.2, 51.2)
                ctx.lineTo(5.8, 46.2)
                ctx.lineTo(5.8, 49.4)
                ctx.quadraticCurveTo(13.2, 49.6, 13.8, 57.5)
                ctx.quadraticCurveTo(10.8, 53.3, 5.8, 53.2)
                ctx.lineTo(5.8, 56.2)
                ctx.closePath(); ctx.fill()
            }
        }
    }

    // Blocked sender circle-slash (x=20, y=8, 15x15)
    Canvas {
        id: blockedCanvas
        x: 20; y: 8; width: 15; height: 15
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
        x: 38; y: 8; width: 201.5; height: 15
        text: root.senderText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    // High-priority double exclamation mark (x=238.5, y=7.5, 10x15)
    Canvas {
        id: priorityCanvas
        x: 238.5; y: 7.5; width: 10; height: 15
        visible: root.showHighPriority
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.iconMuted.toString()
            ctx.fillRect(2.0, 2.0, 1.5, 7.2)
            ctx.fillRect(2.0, 10.8, 1.5, 1.6)
            ctx.fillRect(6.2, 2.0, 1.5, 7.2)
            ctx.fillRect(6.2, 10.8, 1.5, 1.6)
        }
    }

    Text {
        x: 641; y: 9; width: 44.5; height: 14
        text: root.mailboxText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Text {
        x: 687.5; y: 9; width: 35.5; height: 14
        text: root.dateText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // "TO" pill badge (x=20, y=30.5, 18.5x9)
    Rectangle {
        x: 20; y: 30.5; width: 18.5; height: 9; radius: 1.5
        color: root.badgeBg
        Text {
            anchors.fill: parent
            text: root.badgeText
            color: root.badgeInk
            font.family: Theme.uiFont; font.pixelSize: 7; font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 7 })
        }
    }

    Text {
        x: 43.5; y: 27.5; width: 197; height: 15
        text: root.subjectText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 242.5; y: 27.5; width: 27; height: 15
        text: root.sizeText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    // Status icons row: muted bell, clock, paperclip, flag, extension puzzle (x=275.5..378.5)
    Canvas {
        id: statusIcons
        x: 275; y: 26; width: 105; height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var c = root.iconMuted.toString()
            ctx.fillStyle = c; ctx.strokeStyle = c; ctx.lineCap = "round"; ctx.lineJoin = "round"

            // 1. Muted bell (local x=0.5..15.5)
            if (root.showMuted) {
                ctx.beginPath()
                ctx.moveTo(4.0, 12.2); ctx.lineTo(12.2, 12.2)
                ctx.lineTo(11.2, 9.6); ctx.lineTo(11.2, 6.2)
                ctx.arc(8.1, 6.2, 3.1, 0, Math.PI, true)
                ctx.lineTo(5.0, 9.6); ctx.closePath(); ctx.fill()
                ctx.beginPath(); ctx.arc(8.1, 13.6, 1.3, 0, Math.PI * 2); ctx.fill()
                ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(2.0, 2.2); ctx.lineTo(14.0, 14.2); ctx.stroke()
            }

            // 2. Clock (local x=21.5..36.5)
            if (root.showRemindMe) {
                ctx.lineWidth = 1.25
                ctx.beginPath(); ctx.arc(29.0, 9.0, 5.8, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(29.0, 5.5); ctx.lineTo(29.0, 9.2); ctx.lineTo(31.8, 10.6); ctx.stroke()
            }

            // 3. Paperclip (local x=42.5..57.5)
            if (root.showAttachment) {
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.moveTo(47.2, 11.2); ctx.lineTo(53.0, 5.4)
                ctx.arc(51.4, 3.8, 2.2, 0.25 * Math.PI, -0.75 * Math.PI, true)
                ctx.lineTo(44.8, 10.4)
                ctx.arc(46.8, 12.4, 2.8, 0.75 * Math.PI, -0.25 * Math.PI, true)
                ctx.lineTo(53.2, 6.0)
                ctx.stroke()
            }

            // 4. Flag (local x=63.5..78.5)
            if (root.showFlag) {
                ctx.lineWidth = 1.3
                ctx.beginPath(); ctx.moveTo(66.2, 3.0); ctx.lineTo(66.2, 14.6); ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(66.5, 3.2)
                ctx.quadraticCurveTo(69.8, 2.2, 72.2, 3.5)
                ctx.quadraticCurveTo(74.4, 4.5, 76.6, 3.4)
                ctx.lineTo(76.6, 9.6)
                ctx.quadraticCurveTo(74.4, 10.7, 72.2, 9.7)
                ctx.quadraticCurveTo(69.8, 8.4, 66.5, 9.4)
                ctx.closePath(); ctx.fill()
            }

            // 5. Puzzle extension piece (local x=84.5..103.5)
            if (root.showExtension) {
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(87.0, 4.0)
                ctx.lineTo(97.5, 4.0)
                ctx.lineTo(97.5, 7.0)
                ctx.arc(99.5, 8.8, 2.0, -Math.PI * 0.6, Math.PI * 0.6, false)
                ctx.lineTo(97.5, 13.8)
                ctx.lineTo(87.0, 13.8)
                ctx.lineTo(87.0, 10.6)
                ctx.arc(88.6, 8.8, 1.8, Math.PI * 0.55, -Math.PI * 0.55, true)
                ctx.closePath(); ctx.stroke()
            }
        }
    }

    Text {
        x: 20; y: 47; width: 703; height: 90
        text: root.snippetText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight; lineHeight: 15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
