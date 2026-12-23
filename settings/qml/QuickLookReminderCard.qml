import QtQuick
import Ambrosia 1.0

// Quick Look Spotlight Reminder preview card — macOS 27.3 Golden Gate
// QuickLookUI.framework/Reminder.qldisplay/QLReminderViewSpotlight.nib (390x373).
Item {
    id: root
    implicitWidth: 390
    implicitHeight: 373

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Reminders Title"
    property string dueDateText: "Due Date"
    property bool completed: true

    signal toggled(bool completed)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia tilted Reminders notepad emblem (64x64 at x=38, y=20)
    Canvas {
        id: notepadCanvas
        x: 38
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            ctx.translate(32, 32)
            ctx.rotate(-0.14)

            // Soft drop shadow
            ctx.fillStyle = isDark ? "rgba(0,0,0,0.42)" : "rgba(0,0,0,0.16)"
            ctx.beginPath()
            ctx.roundedRect(-20, -25.5, 42, 53, 6, 6)
            ctx.fill()

            // Bottom card edge stack
            ctx.fillStyle = "#2c2c2c"
            ctx.beginPath()
            ctx.roundedRect(-21, -24.5, 42, 52, 5.5, 5.5)
            ctx.fill()

            // Main notepad sheet
            var grad = ctx.createLinearGradient(0, -26, 0, 26)
            grad.addColorStop(0, "#ffffff")
            grad.addColorStop(1, "#f2f2f2")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(-21, -26, 42, 51, 5.5, 5.5)
            ctx.fill()

            ctx.strokeStyle = isDark ? "#787878" : "#9c9c9c"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.roundedRect(-21, -26, 42, 51, 5.5, 5.5)
            ctx.stroke()

            // 4 colored checklist dots + horizontal lines
            var dots = ["#ff9500", "#0088ff", "#4cd964", "#c654e8"]
            for (var i = 0; i < 4; i++) {
                var cy = -15.5 + i * 10.5
                ctx.fillStyle = dots[i]
                ctx.beginPath()
                ctx.arc(-13, cy, 3.3, 0, Math.PI * 2)
                ctx.fill()

                ctx.strokeStyle = "#c8c8c8"
                ctx.lineWidth = 0.75
                ctx.beginPath()
                ctx.moveTo(-6, cy + 1.5)
                ctx.lineTo(16, cy + 1.5)
                ctx.stroke()
            }
            ctx.restore()
        }
    }

    // Completion radio ring (x=140, y=41, 16x16)
    Item {
        x: 140
        y: 41
        width: 16
        height: 16

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: "transparent"
            border.width: 1
            border.color: "#000000"
        }

        Rectangle {
            visible: root.completed
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 5
            color: "#000000"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.completed = !root.completed
                root.toggled(root.completed)
            }
        }
    }

    Text {
        x: 160
        y: 31.5
        width: 210
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 160
        y: 47.5
        width: 210
        height: 16
        text: root.dueDateText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
