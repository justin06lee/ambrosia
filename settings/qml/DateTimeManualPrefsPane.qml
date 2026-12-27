// DateTimeManualPrefsPane.qml — macOS 27.3 Date & Time manual calendar & analog clock preference pane
// Nib: DateAndTime.prefPane/TimePref.nib (622×376 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 622
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool hostedInSheet: false
    color: dark ? "#242222" : "#ffffff"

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
    signal revertClicked()
    signal saveClicked()
    signal automaticToggled(bool on)

    onHourChanged: analogClock.requestPaint()
    onMinuteChanged: analogClock.requestPaint()
    onSecondChanged: analogClock.requestPaint()
    onPmChanged: analogClock.requestPaint()

    function setFromDate(d) {
        if (!d) return;
        year = d.getFullYear();
        month = d.getMonth() + 1;
        day = d.getDate();
        const h24 = d.getHours();
        pm = h24 >= 12;
        const h12 = h24 % 12;
        hour = h12 === 0 ? 12 : h12;
        minute = d.getMinutes();
        second = d.getSeconds();
    }
    function stepDay(delta) {
        const d = new Date(year, month - 1, day + delta);
        year = d.getFullYear();
        month = d.getMonth() + 1;
        day = d.getDate();
    }
    function stepMonth(delta) {
        const target = new Date(year, month - 1 + delta, 1);
        const maxDay = new Date(target.getFullYear(), target.getMonth() + 1, 0).getDate();
        year = target.getFullYear();
        month = target.getMonth() + 1;
        day = Math.min(day, maxDay);
    }
    function stepMinute(delta) {
        const h24 = (hour % 12) + (pm ? 12 : 0);
        let total = h24 * 60 + minute + delta;
        total = ((total % 1440) + 1440) % 1440;
        const nh = Math.floor(total / 60);
        pm = nh >= 12;
        const nh12 = nh % 12;
        hour = nh12 === 0 ? 12 : nh12;
        minute = total % 60;
    }
    function formattedIso() {
        const p2 = n => (n < 10 ? "0" : "") + n;
        const h24 = (hour % 12) + (pm ? 12 : 0);
        return year + "-" + p2(month) + "-" + p2(day) + " " + p2(h24) + ":" + p2(minute) + ":" + p2(second);
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: root.visible && !root.hostedInSheet
        onActivated: root.revertClicked()
    }

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color pickerFill: dark ? "#181818" : "#ffffff"
    readonly property color pickerBorder: dark ? "#2e2c2c" : "#ebebeb"
    readonly property color comboBtnFill: dark ? "#323232" : "#ececec"
    readonly property color comboChevInk: dark ? "#dad9d9" : "#303030"
    readonly property color stepFill: dark ? "#353333" : "#ebebeb"
    readonly property color stepDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepChev: dark ? "#a4a3a3" : "#767676"
    readonly property color calBg: dark ? "#2d2d2d" : "#ffffff"
    readonly property color calTopBorder: dark ? "#413f3f" : "#ebebeb"
    readonly property color calBorder: dark ? "#393838" : "#ebebeb"
    readonly property color calBotBorder: dark ? "#5d5b5b" : "#c2c2c2"
    readonly property color calDiv: dark ? "#464646" : "#e9e9e9"
    readonly property color calTitleInk: dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color calHdrInk: dark ? "#a8a8a8" : "#8b8b8b"
    readonly property color calDayInk: dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color calOutInk: dark ? "#686868" : "#c5c5c5"
    readonly property color calSelFill: dark ? "#464646" : "#dcdcdc"

    // Top row: Set date and time automatically + NTP combo box
    Rectangle {
        x: 50; y: 22; width: 16; height: 16; radius: 4.5
        color: root.cbFill
        MouseArea { anchors.fill: parent; onClicked: { root.automatic = !root.automatic; root.automaticToggled(root.automatic); } }
    }
    Text {
        x: 72; y: 22; height: 16
        text: "Set date and time automatically:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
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
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Rectangle {
            x: parent.width - 28.5; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.comboBtnFill
            Canvas {
                id: ntpChev
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.comboChevInk
                    ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.3, 7.2); ctx.lineTo(11.75, 10.6); ctx.lineTo(15.2, 7.2)
                    ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { ntpChev.requestPaint() } }
            }
        }
    }

    // Section headings
    Text {
        x: 160; y: 53; width: 92; height: 16
        text: "Today's Date"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 380; y: 53; width: 93; height: 16
        text: "Current Time"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Date field + stepper
    Rectangle {
        x: 153.5; y: 73; width: 80; height: 26; radius: 6
        color: root.pickerFill; border.width: 1; border.color: root.pickerBorder
        Text {
            anchors.centerIn: parent
            text: root.month + "/" + root.day + "/" + root.year
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
        }
    }
    Rectangle {
        x: 236.5; y: 74; width: 20; height: 24; radius: 5
        color: root.stepFill
        Rectangle { x: 2; y: 11.5; width: 16; height: 1; color: root.stepDiv }
        Canvas {
            id: dateStep
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.stepChev
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.8); ctx.lineTo(10.0, 5.2); ctx.lineTo(13.8, 8.8)
                ctx.moveTo(6.2, 15.2); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.2)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { dateStep.requestPaint() } }
        }
        MouseArea {
            objectName: "dtManualDateUp"
            x: 0; y: 0; width: parent.width; height: 12
            onClicked: root.stepDay(1)
        }
        MouseArea {
            objectName: "dtManualDateDown"
            x: 0; y: 12; width: parent.width; height: 12
            onClicked: root.stepDay(-1)
        }
    }

    // Month calendar grid (x: 137, y: 107, 136.5x146)
    Rectangle {
        x: 137; y: 107; width: 136.5; height: 146
        color: root.calBg
        border.width: 0.5
        border.color: root.calBorder

        Rectangle {
            x: 0; y: 0; width: parent.width; height: 0.5
            color: root.calTopBorder
        }
        Rectangle {
            x: 0; y: parent.height - 0.5; width: parent.width; height: 0.5
            color: root.calBotBorder
        }

        readonly property var monthNames: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        Text {
            x: 3; y: 4; height: 15
            text: (parent.monthNames[Math.max(0, Math.min(11, root.month - 1))] || "Jan") + " " + root.year
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            color: root.calTitleInk
            verticalAlignment: Text.AlignVCenter
        }

        // Prev / Today / Next glyphs
        Canvas {
            id: calNav
            x: 96; y: 5; width: 38; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
            Connections { target: root; function onDarkChanged() { calNav.requestPaint() } }
            MouseArea { objectName: "dtManualPrevMonth"; x: 0; y: 0; width: 12; height: 12; onClicked: root.stepMonth(-1) }
            MouseArea { objectName: "dtManualToday"; x: 13; y: 0; width: 12; height: 12; onClicked: root.setFromDate(new Date()) }
            MouseArea { objectName: "dtManualNextMonth"; x: 26; y: 0; width: 12; height: 12; onClicked: root.stepMonth(1) }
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

        // Dynamic 42-cell month grid (matches Feb 2020 when year=2020, month=2)
        readonly property var calDays: {
            const firstDow = new Date(root.year, root.month - 1, 1).getDay();
            const daysInMonth = new Date(root.year, root.month, 0).getDate();
            const prevDays = new Date(root.year, root.month - 1, 0).getDate();
            const cells = [];
            for (let i = firstDow - 1; i >= 0; --i)
                cells.push({ d: prevDays - i, cur: false });
            for (let d = 1; d <= daysInMonth; ++d)
                cells.push({ d: d, cur: true });
            let nextD = 1;
            while (cells.length < 42)
                cells.push({ d: nextD++, cur: false });
            return cells;
        }

        Repeater {
            model: parent.calDays
            Item {
                required property int index
                required property var modelData
                objectName: modelData.cur ? ("dtManualDay_" + modelData.d) : ""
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
            color: root.labelInk
        }
    }
    Rectangle {
        x: 460; y: 73; width: 20; height: 24; radius: 5
        color: root.stepFill
        Rectangle { x: 2; y: 11.5; width: 16; height: 1; color: root.stepDiv }
        Canvas {
            id: timeStep
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.stepChev
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.8); ctx.lineTo(10.0, 5.2); ctx.lineTo(13.8, 8.8)
                ctx.moveTo(6.2, 15.2); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.2)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { timeStep.requestPaint() } }
        }
        MouseArea {
            objectName: "dtManualTimeUp"
            x: 0; y: 0; width: parent.width; height: 12
            onClicked: root.stepMinute(1)
        }
        MouseArea {
            objectName: "dtManualTimeDown"
            x: 0; y: 12; width: parent.width; height: 12
            onClicked: root.stepMinute(-1)
        }
    }

    // Classic macOS Analog Clock (120x120 at x: 367, y: 122.5)
    Canvas {
        id: analogClock
        x: 367; y: 122.5; width: 120; height: 120
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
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

    // Revert & Save buttons
    Rectangle {
        x: 241.5; y: 265; width: 63.5; height: 24; radius: 6
        color: revertMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Revert"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { id: revertMa; objectName: "dtManualRevertBtn"; anchors.fill: parent; onClicked: root.revertClicked() }
    }
    Rectangle {
        x: 317; y: 265; width: 63.5; height: 24; radius: 6
        color: saveMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { id: saveMa; objectName: "dtManualSaveBtn"; anchors.fill: parent; onClicked: root.saveClicked() }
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
        color: langMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Open Language & Region..."
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        MouseArea { id: langMa; objectName: "dtManualLangBtn"; anchors.fill: parent; onClicked: root.openLanguageRegionClicked() }
    }
}
