import QtQuick
import Ambrosia 1.0

// Notes Graphical Calendar & Analog Clock Date Picker sheet — macOS 27.3 Golden Gate
// NotesUI.framework/ICMDatePickerDebugWindowController.nib (698x332).
Item {
    id: root
    implicitWidth: 698
    implicitHeight: 332

    property bool dark: Theme.dark
    property bool matchNib: false
    property string monthTitle: "Feb 1982"
    property int selectedDay: 13
    property int clockHours: 1
    property int clockMinutes: 0
    property int clockSeconds: 0
    property string meridiem: "AM"
    property string summaryText: "February 13, 1982 at 1:00 AM"

    signal cancelled()
    signal dateSet(int day)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color calBg: dark ? "#292929" : "#ffffff"
    readonly property color calBorder: dark ? "#413f3f" : "#d4d4d4"
    readonly property color calRule: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color calHeaderInk: dark ? "#dedede" : "#262626"
    readonly property color calNavInk: dark ? "#9a9a9a" : "#787878"
    readonly property color calWeekdayInk: dark ? "#9d9d9d" : "#767676"
    readonly property color calDayInk: dark ? "#e5e5e5" : "#1c1c1c"
    readonly property color calDimInk: dark ? "#686868" : "#a3a3a3"
    readonly property color calSelFill: dark ? "#464646" : "#dcdcdc"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454343" : "#dcdcdc"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    readonly property var weekDays: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
    readonly property var feb1982Cells: [
        { d: 31, cur: false }, { d: 1, cur: true }, { d: 2, cur: true }, { d: 3, cur: true }, { d: 4, cur: true }, { d: 5, cur: true }, { d: 6, cur: true },
        { d: 7, cur: true }, { d: 8, cur: true }, { d: 9, cur: true }, { d: 10, cur: true }, { d: 11, cur: true }, { d: 12, cur: true }, { d: 13, cur: true },
        { d: 14, cur: true }, { d: 15, cur: true }, { d: 16, cur: true }, { d: 17, cur: true }, { d: 18, cur: true }, { d: 19, cur: true }, { d: 20, cur: true },
        { d: 21, cur: true }, { d: 22, cur: true }, { d: 23, cur: true }, { d: 24, cur: true }, { d: 25, cur: true }, { d: 26, cur: true }, { d: 27, cur: true },
        { d: 28, cur: true }, { d: 1, cur: false }, { d: 2, cur: false }, { d: 3, cur: false }, { d: 4, cur: false }, { d: 5, cur: false }, { d: 6, cur: false },
        { d: 7, cur: false }, { d: 8, cur: false }, { d: 9, cur: false }, { d: 10, cur: false }, { d: 11, cur: false }, { d: 12, cur: false }, { d: 13, cur: false }
    ]

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Graphical Calendar Box (x=212, y=21, w=136.5, h=146)
    Rectangle {
        id: calBox
        x: 212
        y: 21
        width: 136.5
        height: 146
        color: root.calBg
        border.width: 0.5
        border.color: root.calBorder

        // Month & year title
        Text {
            x: 3
            y: 3
            text: root.monthTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: root.calHeaderInk
        }

        // Month stepper arrows (◀ ● ▶)
        Canvas {
            x: 94
            y: 4
            width: 40
            height: 12
            property color ink: root.calNavInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = ink
                // Left triangle
                ctx.beginPath()
                ctx.moveTo(9, 2.5)
                ctx.lineTo(3, 6)
                ctx.lineTo(9, 9.5)
                ctx.closePath()
                ctx.fill()
                // Center today dot
                ctx.beginPath()
                ctx.arc(20, 6, 3.3, 0, Math.PI * 2)
                ctx.fill()
                // Right triangle
                ctx.beginPath()
                ctx.moveTo(31, 2.5)
                ctx.lineTo(37, 6)
                ctx.lineTo(31, 9.5)
                ctx.closePath()
                ctx.fill()
            }
        }

        // Weekday header row
        Row {
            x: 4
            y: 22
            spacing: 0
            Repeater {
                model: root.weekDays
                Text {
                    width: 18.4
                    height: 13
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    color: root.calWeekdayInk
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Hairline rule under weekday row (y=36 -> global y=57)
        Rectangle {
            x: 3
            y: 36
            width: parent.width - 6
            height: 1
            color: root.calRule
        }

        // 6x7 Calendar day grid
        Grid {
            x: 4
            y: 39
            columns: 7
            rowSpacing: 0
            columnSpacing: 0
            Repeater {
                model: root.feb1982Cells
                Item {
                    width: 18.4
                    height: 17.5
                    property bool isSel: modelData.cur && modelData.d === root.selectedDay

                    Rectangle {
                        visible: isSel
                        anchors.centerIn: parent
                        width: 18.5
                        height: 17
                        radius: 3
                        color: root.calSelFill
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 3
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.d
                        font.family: Theme.uiFont
                        font.pixelSize: 10
                        color: modelData.cur ? root.calDayInk : root.calDimInk
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: modelData.cur
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectedDay = modelData.d
                    }
                }
            }
        }
    }

    // Metallic-Bezel Analog Clock (x=366.5, y=34, w=120, h=120)
    Canvas {
        id: clockCanvas
        x: 366.5
        y: 34
        width: 120
        height: 120
        property int hrs: root.clockHours
        property int mins: root.clockMinutes
        property int secs: root.clockSeconds
        property string ampm: root.meridiem
        onHrsChanged: requestPaint()
        onMinsChanged: requestPaint()
        onSecsChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 60, cy = 60

            // Outer metallic bezel gradient (#d2e8ee top -> #767574 bottom)
            var bgGrad = ctx.createLinearGradient(0, 0, 0, 120)
            bgGrad.addColorStop(0.0, "#d2e8ee")
            bgGrad.addColorStop(0.45, "#a7b4b8")
            bgGrad.addColorStop(1.0, "#767574")
            ctx.fillStyle = bgGrad
            ctx.beginPath()
            ctx.arc(cx, cy, 59.5, 0, Math.PI * 2)
            ctx.fill()

            // Crisp pearl-white dial face (#fcfdfe)
            ctx.fillStyle = "#fcfdfe"
            ctx.beginPath()
            ctx.arc(cx, cy, 54.0, 0, Math.PI * 2)
            ctx.fill()

            // Subtle inner dial rim
            ctx.strokeStyle = "rgba(0,0,0,0.16)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(cx, cy, 53.5, 0, Math.PI * 2)
            ctx.stroke()

            // Hour numerals 1..12
            ctx.fillStyle = "#000000"
            ctx.font = "13px sans-serif"
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            for (var n = 1; n <= 12; n++) {
                var ang = (n * 30 - 90) * Math.PI / 180.0
                var nx = cx + Math.cos(ang) * 43.5
                var ny = cy + Math.sin(ang) * 43.5
                ctx.fillText(String(n), nx, ny)
            }

            // AM / PM indicator
            ctx.fillStyle = "#9c9c9c"
            ctx.font = "12px sans-serif"
            ctx.fillText(ampm, cx, cy + 19)

            // Hour hand
            var hAng = (((hrs % 12) + mins / 60.0) * 30 - 90) * Math.PI / 180.0
            ctx.strokeStyle = "#000000"
            ctx.lineWidth = 3.0
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.lineTo(cx + Math.cos(hAng) * 30, cy + Math.sin(hAng) * 30)
            ctx.stroke()

            // Minute hand
            var mAng = ((mins + secs / 60.0) * 6 - 90) * Math.PI / 180.0
            ctx.strokeStyle = "#000000"
            ctx.lineWidth = 2.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.lineTo(cx + Math.cos(mAng) * 48, cy + Math.sin(mAng) * 48)
            ctx.stroke()

            // Red second hand
            var sAng = (secs * 6 - 90) * Math.PI / 180.0
            ctx.strokeStyle = "#ff261b"
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx - Math.cos(sAng) * 7, cy - Math.sin(sAng) * 7)
            ctx.lineTo(cx + Math.cos(sAng) * 51, cy + Math.sin(sAng) * 51)
            ctx.stroke()

            // Center pivot
            ctx.fillStyle = "#000000"
            ctx.beginPath()
            ctx.arc(cx, cy, 2.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#ff261b"
            ctx.beginPath()
            ctx.arc(cx, cy, 1.3, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    // Centered status summary label
    Text {
        x: 51
        y: 204
        width: 595
        height: 16
        text: root.matchNib ? "Do not localize" : root.summaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Cancel button (x=236, y=272, w=82, h=24)
    Rectangle {
        x: 236
        y: 272
        width: 82
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Set button (x=382, y=272, w=83, h=24)
    Rectangle {
        x: 382
        y: 272
        width: 83
        height: 24
        radius: 7
        color: setMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Set"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: setMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dateSet(root.selectedDay)
        }
    }
}
