// DateTimeManualPrefsPane.qml — macOS 26 Date & Time manual calendar & analog clock preference pane
// Nib: DateAndTime.prefPane/TimePref-win-622x366 (622x376)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 622
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool automatic: false
    property string timeServer: "Apple (time.apple.com.)"
    property int year: 2020
    property int month: 2
    property int day: 28
    property int hour: 9
    property int minute: 0
    property int second: 0
    property bool pm: false
    signal openLanguageRegionClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color disInk: Theme.dark ? "#686868" : "#a3a3a3"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbDisFill: Theme.dark ? "#292929" : "#e9e9e9"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color pickerFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color pickerBorder: Theme.dark ? "#292929" : "#e3e3e3"
    readonly property color disComboBtn: Theme.dark ? "#212121" : "#f3f3f3"
    readonly property color stepFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color calBg: Theme.dark ? "#232323" : "#ffffff"
    readonly property color calBorder: Theme.dark ? "#2c2c2c" : "#e5e5e5"
    readonly property color calDiv: Theme.dark ? "#363636" : "#dedede"
    readonly property color calHdrInk: Theme.dark ? "#7a7a7a" : "#9c9c9c"
    readonly property color calDayInk: Theme.dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color calOutInk: Theme.dark ? "#666666" : "#a0a0a0"
    readonly property color calSelFill: Theme.dark ? "#464646" : "#dcdcdc"

    // Top row: Set date and time automatically + NTP combo box (disabled state)
    Rectangle {
        x: 50; y: 22; width: 16; height: 16; radius: 4.5
        color: root.cbDisFill
        MouseArea { anchors.fill: parent; onClicked: root.automatic = !root.automatic }
    }
    Text {
        x: 72; y: 22; height: 16
        text: "Set date and time automatically:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.disInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 274; y: 20; width: 278; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 8; y: 0; width: parent.width - 36; height: parent.height
            text: root.timeServer
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.disInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Rectangle {
            x: parent.width - 28.5; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.disComboBtn
            Canvas {
                id: ntpChev
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.disInk
                    ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.3, 7.2); ctx.lineTo(11.75, 10.6); ctx.lineTo(15.2, 7.2)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { ntpChev.requestPaint() } }
            }
        }
    }

    // Date field + stepper
    Rectangle {
        x: 153.5; y: 73; width: 80; height: 26; radius: 6
        color: root.pickerFill; border.width: 1; border.color: root.pickerBorder
        Text {
            anchors.centerIn: parent
            text: root.month + "/" + root.day + "/" + root.year
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.disInk
        }
    }
    Rectangle {
        x: 236.5; y: 74; width: 20; height: 24; radius: 5
        color: root.stepFill
        Canvas {
            id: dateStep
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.disInk
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.8); ctx.lineTo(10.0, 5.2); ctx.lineTo(13.8, 8.8)
                ctx.moveTo(6.2, 15.2); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.2)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { dateStep.requestPaint() } }
        }
    }

    // Month calendar grid (x: 137, y: 107, 136.5x146)
    Rectangle {
        x: 137; y: 107; width: 136.5; height: 146
        color: root.calBg
        border.width: 1
        border.color: root.calBorder

        Text {
            x: 3; y: 4; height: 15
            text: "Feb 2020"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            color: root.calHdrInk
            verticalAlignment: Text.AlignVCenter
        }

        // Prev / Today / Next glyphs
        Canvas {
            id: calNav
            x: 96; y: 5; width: 38; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = root.calHdrInk
                // Left triangle
                ctx.beginPath()
                ctx.moveTo(1, 6); ctx.lineTo(7, 2.5); ctx.lineTo(7, 9.5); ctx.closePath(); ctx.fill()
                // Center dot
                ctx.beginPath()
                ctx.arc(19, 6, 3.2, 0, Math.PI * 2); ctx.fill()
                // Right triangle
                ctx.beginPath()
                ctx.moveTo(37, 6); ctx.lineTo(31, 2.5); ctx.lineTo(31, 9.5); ctx.closePath(); ctx.fill()
            }
            Connections { target: Theme; function onDarkChanged() { calNav.requestPaint() } }
        }

        // Weekday headers
        Repeater {
            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
            Text {
                required property int index
                required property string modelData
                x: 4 + index * 18.6; y: 23; width: 18; height: 12
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold
                color: root.calHdrInk
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Rectangle { x: 1; y: 36; width: 134.5; height: 1; color: root.calDiv }

        // 42 day cells (Feb 2020 starts Sat Feb 1)
        readonly property var calDays: [
            {d:26,cur:false},{d:27,cur:false},{d:28,cur:false},{d:29,cur:false},{d:30,cur:false},{d:31,cur:false},{d:1,cur:true},
            {d:2,cur:true},{d:3,cur:true},{d:4,cur:true},{d:5,cur:true},{d:6,cur:true},{d:7,cur:true},{d:8,cur:true},
            {d:9,cur:true},{d:10,cur:true},{d:11,cur:true},{d:12,cur:true},{d:13,cur:true},{d:14,cur:true},{d:15,cur:true},
            {d:16,cur:true},{d:17,cur:true},{d:18,cur:true},{d:19,cur:true},{d:20,cur:true},{d:21,cur:true},{d:22,cur:true},
            {d:23,cur:true},{d:24,cur:true},{d:25,cur:true},{d:26,cur:true},{d:27,cur:true},{d:28,cur:true},{d:29,cur:true},
            {d:1,cur:false},{d:2,cur:false},{d:3,cur:false},{d:4,cur:false},{d:5,cur:false},{d:6,cur:false},{d:7,cur:false}
        ]

        Repeater {
            model: parent.calDays
            Item {
                required property int index
                required property var modelData
                property int col: index % 7
                property int row: Math.floor(index / 7)
                x: 4 + col * 18.6; y: 39 + row * 17.5
                width: 18; height: 16

                Rectangle {
                    anchors.fill: parent; radius: 3
                    color: root.calSelFill
                    visible: modelData.cur && modelData.d === root.day
                }
                Text {
                    anchors.centerIn: parent
                    text: modelData.d
                    font.family: Theme.uiFont; font.pixelSize: 10
                    color: modelData.cur ? root.calDayInk : root.calOutInk
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (modelData.cur) root.day = modelData.d
                }
            }
        }
    }

    // Time field + stepper
    Rectangle {
        x: 372; y: 72; width: 85; height: 26; radius: 6
        color: root.pickerFill; border.width: 1; border.color: root.pickerBorder
        Text {
            anchors.centerIn: parent
            text: root.hour + ":" + (root.minute < 10 ? "0" : "") + root.minute + ":" + (root.second < 10 ? "0" : "") + root.second + (root.pm ? " PM" : " AM")
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.disInk
        }
    }
    Rectangle {
        x: 460; y: 73; width: 20; height: 24; radius: 5
        color: root.stepFill
        Canvas {
            id: timeStep
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.disInk
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.8); ctx.lineTo(10.0, 5.2); ctx.lineTo(13.8, 8.8)
                ctx.moveTo(6.2, 15.2); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.2)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { timeStep.requestPaint() } }
        }
    }

    // Classic macOS Analog Clock (120x120 at x: 367, y: 122.5)
    Canvas {
        id: analogClock
        x: 367; y: 122.5; width: 120; height: 120
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = 60, cy = 60

            // Outer brushed metallic bezel
            var grad = ctx.createLinearGradient(0, 0, 0, 120)
            grad.addColorStop(0.0, "#d2e8ee")
            grad.addColorStop(0.5, "#a7b4b8")
            grad.addColorStop(1.0, "#767574")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.arc(cx, cy, 59.5, 0, Math.PI * 2)
            ctx.fill()

            // Inner off-white clock face (#fcfdfe) with subtle rim
            ctx.fillStyle = "#fcfdfe"
            ctx.strokeStyle = "#9d9e9f"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(cx, cy, 53.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            // Numerals 1..12
            ctx.fillStyle = "#000000"
            ctx.font = "12px '" + Theme.uiFont + "'"
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            for (var n = 1; n <= 12; n++) {
                var a = (n - 3) * Math.PI / 6
                var r = 44.0
                ctx.fillText(String(n), cx + r * Math.cos(a), cy + r * Math.sin(a))
            }

            // AM / PM label
            ctx.fillStyle = "#989898"
            ctx.font = "12px '" + Theme.uiFont + "'"
            ctx.fillText(root.pm ? "PM" : "AM", cx, cy + 17)

            // Hour hand (9:00)
            var ha = ((root.hour % 12) + root.minute / 60.0 - 3) * Math.PI / 6
            ctx.strokeStyle = "#000000"
            ctx.lineWidth = 2.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.lineTo(cx + 32 * Math.cos(ha), cy + 32 * Math.sin(ha))
            ctx.stroke()

            // Minute hand (12:00)
            var ma = (root.minute - 15) * Math.PI / 30
            ctx.lineWidth = 2.4
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.lineTo(cx + 46 * Math.cos(ma), cy + 46 * Math.sin(ma))
            ctx.stroke()

            // Red second hand
            var sa = (root.second - 15) * Math.PI / 30
            ctx.strokeStyle = "#d92020"
            ctx.lineWidth = 1.2
            ctx.beginPath()
            ctx.moveTo(cx - 5 * Math.cos(sa), cy - 5 * Math.sin(sa))
            ctx.lineTo(cx + 49 * Math.cos(sa), cy + 49 * Math.sin(sa))
            ctx.stroke()

            // Center pivot
            ctx.fillStyle = "#d92020"
            ctx.beginPath()
            ctx.arc(cx, cy, 2.2, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    // Bottom footer row
    Text {
        x: 30; y: 331; height: 15
        text: "To set date and time formats, use Language & Region preferences."
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 388; y: 328; width: 163; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Open Language & Region..."
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.openLanguageRegionClicked() }
    }
}
