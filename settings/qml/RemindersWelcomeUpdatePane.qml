import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Reminders.app TTRMWelcomeController.storyboardc:TTRMWelcomeController (768x1146).
// Reminders welcome & upgrade sheet with original Ambrosia hero illustration, six feature rows,
// and capsule action bar.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headlineText: "Stay Up to Date"
    property string subtitleText: matchNib
        ? "Updating reminders is quick to do, free, and enables\nthe latest features."
        : "Updating reminders is quick to do, free, and enables the latest features."

    signal continueClicked()
    signal updateLaterClicked()
    signal updateNowClicked()

    implicitWidth: 768
    implicitHeight: 1146

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color badgeBlue: dark ? "#077ad1" : "#349ffe"
    readonly property color badgeGreen: dark ? "#2fd157" : "#34c759"
    readonly property color badgeOrange: dark ? "#ff922f" : "#ff8d27"
    readonly property color badgeYellow: dark ? "#ffd601" : "#ffcc00"
    readonly property color badgeGray: dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Original Ambrosia hero banner artwork (600x200 at x=84, y=21)
    Canvas {
        id: heroCanvas
        x: 84
        y: 21
        width: 600
        height: 200
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.clearRect(0, 0, width, height)

            // Subtle ambient pattern of rounded icon tiles fading toward edges
            var tileAlpha = isDark ? 0.055 : 0.05
            ctx.strokeStyle = isDark ? "rgba(255,255,255," + tileAlpha + ")" : "rgba(0,0,0," + tileAlpha + ")"
            ctx.lineWidth = 1.4
            var cols = 9, rows = 4
            for (var r = 0; r < rows; r++) {
                for (var c = 0; c < cols; c++) {
                    var cx = 36 + c * 66 + (r % 2) * 24
                    var cy = 22 + r * 46
                    var dx = (cx - 300) / 300.0
                    var dy = (cy - 92) / 110.0
                    var fade = Math.max(0, 1.0 - (dx * dx + dy * dy) * 0.72)
                    if (fade < 0.12) continue
                    ctx.save()
                    ctx.globalAlpha = fade
                    ctx.translate(cx, cy)
                    ctx.rotate(((c + r * 3) % 5 - 2) * 0.14)
                    ctx.beginPath()
                    ctx.roundedRect(-11, -11, 22, 22, 6, 6)
                    ctx.stroke()
                    ctx.restore()
                }
            }

            // Far-left warm amber list card
            ctx.save()
            ctx.translate(184, 126)
            ctx.rotate(-0.22)
            var gL2 = ctx.createLinearGradient(0, -24, 0, 24)
            gL2.addColorStop(0, "#ffe49e")
            gL2.addColorStop(1, "#f2b84b")
            ctx.fillStyle = gL2
            ctx.beginPath()
            ctx.roundedRect(-24, -24, 48, 48, 13, 13)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(-12, -8, 24, 5, 2.5, 2.5)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(-12, 2, 17, 5, 2.5, 2.5)
            ctx.fill()
            ctx.restore()

            // Far-right peach card
            ctx.save()
            ctx.translate(418, 128)
            ctx.rotate(0.22)
            var gR2 = ctx.createLinearGradient(0, -24, 0, 24)
            gR2.addColorStop(0, "#ffd8a8")
            gR2.addColorStop(1, "#f59f45")
            ctx.fillStyle = gR2
            ctx.beginPath()
            ctx.roundedRect(-24, -24, 48, 48, 13, 13)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(0, 0, 9, 0, Math.PI * 2)
            ctx.fill()
            ctx.restore()

            // Mid-left emerald green checklist disc
            ctx.save()
            ctx.translate(226, 124)
            ctx.rotate(-0.14)
            var gL1 = ctx.createLinearGradient(0, -40, 0, 40)
            gL1.addColorStop(0, "#4ce374")
            gL1.addColorStop(1, "#1ea846")
            ctx.fillStyle = gL1
            ctx.beginPath()
            ctx.arc(0, 0, 40, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(-22, -14, 44, 28, 6, 6)
            ctx.fill()
            ctx.fillStyle = "#22b14c"
            ctx.fillRect(-22, -6, 44, 5)
            ctx.restore()

            // Mid-right purple briefcase disc
            ctx.save()
            ctx.translate(376, 128)
            ctx.rotate(0.24)
            var gR1 = ctx.createLinearGradient(0, -40, 0, 40)
            gR1.addColorStop(0, "#cf6bff")
            gR1.addColorStop(1, "#8d2ce6")
            ctx.fillStyle = gR1
            ctx.beginPath()
            ctx.arc(0, 0, 40, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(-20, -11, 40, 26, 6, 6)
            ctx.fill()
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 3.5
            ctx.beginPath()
            ctx.roundedRect(-9, -18, 18, 9, 3, 3)
            ctx.stroke()
            ctx.restore()

            // Center sky-blue home card
            ctx.save()
            ctx.translate(298, 124)
            var gC = ctx.createLinearGradient(0, -52, 0, 52)
            gC.addColorStop(0, "#a9ceff")
            gC.addColorStop(1, "#72a6f0")
            ctx.fillStyle = gC
            ctx.beginPath()
            ctx.roundedRect(-48, -50, 96, 100, 26, 26)
            ctx.fill()

            // Original house emblem inside center card
            ctx.fillStyle = "#f7efe4"
            ctx.beginPath()
            ctx.roundedRect(-20, -4, 40, 32, 4, 4)
            ctx.fill()
            ctx.fillStyle = "#c94b36"
            ctx.beginPath()
            ctx.moveTo(-26, -2)
            ctx.lineTo(0, -24)
            ctx.lineTo(26, -2)
            ctx.closePath()
            ctx.fill()
            ctx.fillStyle = "#8a5233"
            ctx.beginPath()
            ctx.roundedRect(-6, 10, 12, 18, 2, 2)
            ctx.fill()
            // Green tree beside house
            ctx.fillStyle = "#3ca844"
            ctx.beginPath()
            ctx.arc(-20, -14, 13, 0, Math.PI * 2)
            ctx.fill()

            // Bottom-right blue smart-list gear badge
            ctx.fillStyle = "#0a7bff"
            ctx.beginPath()
            ctx.roundedRect(8, 8, 44, 44, 13, 13)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(30, 30, 10, 0, Math.PI * 2)
            ctx.fill()
            for (var k = 0; k < 8; k++) {
                var a = k * Math.PI / 4
                ctx.save()
                ctx.translate(30 + Math.cos(a) * 11, 30 + Math.sin(a) * 11)
                ctx.rotate(a)
                ctx.fillRect(-2.5, -2.5, 5, 5)
                ctx.restore()
            }
            ctx.fillStyle = "#0a7bff"
            ctx.beginPath()
            ctx.arc(30, 30, 4.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.restore()
        }
    }

    // Headline ("Stay Up to Date", 32pt Bold)
    Text {
        x: 52
        y: 255
        width: 664
        height: 38
        text: root.headlineText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 32
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Subtitle (16pt Regular, 2 lines)
    Text {
        x: 184.5
        y: 343
        width: 399
        height: 38
        text: root.subtitleText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 19
        lineHeightMode: Text.FixedHeight
    }

    // Row 0: Personalize and Customize
    Text {
        x: 276.5
        y: 415
        width: 305
        height: 19
        text: "Personalize and Customize"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.DemiBold
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 276.5
        y: 439
        width: 305
        height: 32
        text: root.matchNib
            ? "Choose your list colors, emoji icons, and create\nCustom Smart Lists."
            : "Choose your list colors, emoji icons, and create Custom Smart Lists."
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Row 1: Better Lists and Collaboration + blue collaboration glyph
    Canvas {
        x: 206.5
        y: 527
        width: 18
        height: 16
        property color ink: root.badgeBlue
        onInkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.fillStyle = ink
            ctx.lineWidth = 1.5
            ctx.beginPath()
            ctx.arc(9.5, 5.5, 3, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(9.5, 14.5, 6, Math.PI * 1.15, Math.PI * 1.85)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(15, 7, 2.2, 0, Math.PI * 2)
            ctx.fill()
        }
    }
    Text {
        x: 276.5
        y: 507
        width: 305
        height: 19
        text: "Better Lists and Collaboration"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.DemiBold
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 276.5
        y: 531
        width: 305
        height: 32
        text: root.matchNib
            ? "Use Grocery lists and iCloud powered\ncollaboration to help manage your life."
            : "Use Grocery lists and iCloud powered collaboration to help manage your life."
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Dynamic feature rows 1..4 (matching storyboard placeholders in matchNib mode)
    Repeater {
        model: [
            { yBadge: 619, yTitle: 607, yBody: 631, col: root.badgeGreen,
              tNib: "welcomeFeature1.titleLabel", bNib: "welcomeFeature1.bodyLabel",
              tLive: "Grocery & Section Sorting", bLive: "Automatically group shopping items by aisle." },
            { yBadge: 711, yTitle: 699, yBody: 723, col: root.badgeOrange,
              tNib: "welcomeFeature2.titleLabel", bNib: "welcomeFeature2.bodyLabel",
              tLive: "Column View Boards", bLive: "Organize multi-step projects across columns." },
            { yBadge: 803, yTitle: 791, yBody: 815, col: root.badgeYellow,
              tNib: "welcomeFeature3.titleLabel", bNib: "welcomeFeature3.bodyLabel",
              tLive: "Early Reminders", bLive: "Get notified ahead of upcoming due dates." },
            { yBadge: 895, yTitle: 883, yBody: 907, col: root.badgeGray,
              tNib: "welcomeFeature4.titleLabel", bNib: "welcomeFeature4.bodyLabel",
              tLive: "Templates & Smart Lists", bLive: "Reuse checklists and filter tasks dynamically." }
        ]
        Item {
            Rectangle {
                x: 210
                y: modelData.yBadge + 0.5
                width: 14
                height: 14
                radius: 7
                color: modelData.col
                Text {
                    anchors.centerIn: parent
                    text: "?"
                    color: root.dark ? "#1e1e1e" : "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }
            Text {
                x: 276.5
                y: modelData.yTitle
                width: 305
                height: 19
                text: root.matchNib ? modelData.tNib : modelData.tLive
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 16
                font.weight: Font.DemiBold
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 276.5
                y: modelData.yBody
                width: 305
                height: 16
                text: root.matchNib ? modelData.bNib : modelData.bLive
                color: root.secondaryInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Bottom capsule action buttons (y=1043, h=28, r=14)
    Repeater {
        model: [
            { bx: 139.5, bw: 82.5, label: "Continue", act: 0 },
            { bx: 260.0, bw: 82.5, label: "Continue", act: 0 },
            { bx: 380.5, bw: 107.5, label: "Update Later", act: 1 },
            { bx: 526.0, bw: 103.0, label: "Update Now", act: 2 }
        ]
        Rectangle {
            x: modelData.bx
            y: 1043
            width: modelData.bw
            height: 28
            radius: 14
            color: btnMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: modelData.label
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
            MouseArea {
                id: btnMa
                anchors.fill: parent
                onClicked: {
                    if (modelData.act === 0) root.continueClicked()
                    else if (modelData.act === 1) root.updateLaterClicked()
                    else root.updateNowClicked()
                }
            }
        }
    }
}
