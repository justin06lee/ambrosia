import QtQuick
import Ambrosia

// Reminders task list row cell with completion ring, priority indicator, title & notes (macOS 27.3 TTRMRemindersListCellView, 518x49).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool completed: false
    property string priorityText: "!!!"
    property string titleText: "Reminder Title"
    property string notesText: "Notes"

    implicitWidth: 518
    implicitHeight: 49
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color notesInk: root.dark ? "#c9c8c8" : "#404040"
    readonly property color ringInk: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color accentBlue: root.dark ? "#2997ff" : "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular completion checkbox (x=1, y=9, w=15, h=15)
    Canvas {
        x: 1
        y: 9
        width: 15
        height: 15
        property bool cDark: root.dark
        property bool cDone: root.completed
        onCDarkChanged: requestPaint()
        onCDoneChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.completed ? root.accentBlue : root.ringInk
            ctx.lineWidth = 1.25
            ctx.beginPath()
            ctx.arc(7.5, 7.5, 6.2, 0, Math.PI * 2)
            ctx.stroke()
            if (root.completed) {
                ctx.fillStyle = root.accentBlue
                ctx.beginPath()
                ctx.arc(7.5, 7.5, 4.2, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.completed = !root.completed
        }
    }

    // Priority indicator (x=26, y=8)
    Text {
        x: 26
        y: 8
        width: 18
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.priorityText
        color: root.accentBlue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Reminder title (x=53, y=8)
    Text {
        x: 53
        y: 8
        width: 458
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Table View Cell" : root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Notes line (x=26, y=25)
    Text {
        x: 26
        y: 25
        width: 485
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Notes field" : root.notesText
        color: root.notesInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
        font.letterSpacing: -0.1
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }
}
