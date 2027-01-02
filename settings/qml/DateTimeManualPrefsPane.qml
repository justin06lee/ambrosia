// DateTimeManualPrefsPane.qml — macOS 27.3 Date & Time manual calendar & analog clock preference pane
// Nib: DateAndTime.prefPane/TimePref.nib (622×376 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 622
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool matchNib: false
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

    // Snapshot of values when opened so Revert restores everything cleanly
    // without having sent any premature timedated D-Bus calls.
    property bool origAutomatic: false
    property string origTimeServer: "Apple (time.apple.com.)"
    property int origYear: 2020
    property int origMonth: 2
    property int origDay: 28
    property int origHour: 9
    property int origMinute: 0
    property int origSecond: 0
    property bool origPm: false

    readonly property bool manualEnabled: !automatic
    readonly property bool isDirty: automatic !== origAutomatic
        || year !== origYear || month !== origMonth || day !== origDay
        || hour !== origHour || minute !== origMinute || second !== origSecond || pm !== origPm
    readonly property bool canSave: !automatic || (automatic !== origAutomatic)

    signal openLanguageRegionClicked()
    signal revertClicked()
    signal saveClicked()

    onHourChanged: analogClock.requestPaint()
    onMinuteChanged: analogClock.requestPaint()
    onSecondChanged: analogClock.requestPaint()
    onPmChanged: analogClock.requestPaint()
    onAutomaticChanged: {
        dateStep.requestPaint();
        timeStep.requestPaint();
        ntpChev.requestPaint();
        calNav.requestPaint();
        analogClock.requestPaint();
    }

    function snapshotOriginals() {
        origAutomatic = automatic;
        origTimeServer = timeServer;
        origYear = year;
        origMonth = month;
        origDay = day;
        origHour = hour;
        origMinute = minute;
        origSecond = second;
        origPm = pm;
    }
    function revertToOriginals() {
        automatic = origAutomatic;
        timeServer = origTimeServer;
        year = origYear;
        month = origMonth;
        day = origDay;
        hour = origHour;
        minute = origMinute;
        second = origSecond;
        pm = origPm;
    }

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
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.revertClicked()
    }

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color disInk: dark ? "#606060" : "#cbcbcb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color activeDateInk: automatic ? disInk : labelInk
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
        anchors.left: parent.left; anchors.leftMargin: 50; y: 22; width: 16; height: 16; radius: 4.5
        color: root.matchNib ? (root.dark ? "#343232" : "#f5f5f5")
             : (root.automatic ? (root.dark ? "#0a84ff" : "#007aff") : root.cbFill)
        Canvas {
            id: autoCheck
            visible: root.automatic && !root.matchNib
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 5.0)
                ctx.stroke()
            }
            Connections { target: root; function onAutomaticChanged() { autoCheck.requestPaint() } }
        }
        MouseArea {
            objectName: "dtManualAutoCheck"
            anchors.fill: parent
            onClicked: root.automatic = !root.automatic
        }
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 72; y: 22; height: 16
        text: qsTr("Set date and time automatically:")
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: Theme.axesFor(13, root.dark, 400)
        renderType: Text.NativeRendering
        color: root.matchNib ? root.disInk : root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 274; y: 20; width: 278; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            anchors.left: parent.left; anchors.leftMargin: 8; y: 0; width: parent.width - 36; height: parent.height
            text: root.timeServer
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: Theme.axesFor(13, root.dark, 400)
            renderType: Text.NativeRendering
            color: root.matchNib ? root.disInk : root.labelInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 5; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.comboBtnFill
            opacity: root.matchNib ? 0.45 : 1.0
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

    // Section headings (hidden in automatic/locked nib state)
    Text {
        visible: !root.automatic
        anchors.left: parent.left; anchors.leftMargin: 160; y: 53; width: 92; height: 16
        text: qsTr("Today's Date")
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        font.variableAxes: Theme.axesFor(13, root.dark, 700)
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        visible: !root.automatic
        anchors.left: parent.left; anchors.leftMargin: 380; y: 53; width: 93; height: 16
        text: qsTr("Current Time")
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        font.variableAxes: Theme.axesFor(13, root.dark, 700)
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Date field + stepper (disabled & greyed while automatic is on)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 153.5; y: 73; width: 80; height: 26; radius: 6
        color: root.pickerFill; border.width: 1; border.color: root.pickerBorder
        Text {
            anchors.centerIn: parent
            text: root.month + "/" + root.day + "/" + root.year
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: Theme.axesFor(13, root.dark, 400)
            renderType: Text.NativeRendering
            color: root.activeDateInk
        }
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 236.5; y: 74; width: 20; height: 24; radius: 5
        color: root.stepFill
        enabled: root.manualEnabled
        opacity: root.manualEnabled ? 1.0 : 0.45
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 2; y: 11.5; width: 16; height: 1; color: root.stepDiv }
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
            anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 12
            enabled: root.manualEnabled
            onClicked: root.stepDay(1)
        }
        MouseArea {
            objectName: "dtManualDateDown"
            anchors.left: parent.left; anchors.right: parent.right; y: 12; height: 12
            enabled: root.manualEnabled
            onClicked: root.stepDay(-1)
        }
    }

    // Month calendar grid (x: 137, y: 107, 136.5x146)
    // macOS keeps in-month digits, weekday headers, and out-of-month digits at full
    // contrast when automatic is on; only the month/year header & nav arrows dim.
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 137; y: 107; width: 136.5; height: 146
        color: root.calBg
        border.width: 0.5
        border.color: root.calBorder
        enabled: root.manualEnabled

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 0.5
            color: root.calTopBorder
        }
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; y: parent.height - 0.5; height: 0.5
            color: root.calBotBorder
        }

        readonly property var monthNames: [qsTr("Jan"), qsTr("Feb"), qsTr("Mar"), qsTr("Apr"), qsTr("May"), qsTr("Jun"), qsTr("Jul"), qsTr("Aug"), qsTr("Sep"), qsTr("Oct"), qsTr("Nov"), qsTr("Dec")]
        Text {
            anchors.left: parent.left; anchors.leftMargin: 3; y: 4; height: 15
            text: qsTr("%1 %2").arg(parent.monthNames[Math.max(0, Math.min(11, root.month - 1))] || qsTr("Jan")).arg(root.year)
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            font.variableAxes: Theme.axesFor(13, root.dark, 700)
            renderType: Text.NativeRendering
            color: root.automatic ? root.calOutInk : root.calTitleInk
            verticalAlignment: Text.AlignVCenter
        }

        // Prev / Today / Next glyphs (outer Item mirrors to trailing edge; inner Canvas keeps hit areas physically aligned)
        Item {
            anchors.right: parent.right; anchors.rightMargin: 2.5; y: 5; width: 38; height: 12
            Canvas {
                id: calNav
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.fillStyle = root.automatic ? root.calOutInk : root.calHdrInk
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
                MouseArea { objectName: "dtManualPrevMonth"; anchors.left: parent.left; y: 0; width: 12; height: 12; onClicked: root.stepMonth(Theme.isRtl ? 1 : -1) }
                MouseArea { objectName: "dtManualToday"; anchors.left: parent.left; anchors.leftMargin: 13; y: 0; width: 12; height: 12; onClicked: root.setFromDate(new Date()) }
                MouseArea { objectName: "dtManualNextMonth"; anchors.left: parent.left; anchors.leftMargin: 26; y: 0; width: 12; height: 12; onClicked: root.stepMonth(Theme.isRtl ? -1 : 1) }
            }
        }

        // Weekday headers
        Repeater {
            model: [qsTr("Su"), qsTr("Mo"), qsTr("Tu"), qsTr("We"), qsTr("Th"), qsTr("Fr"), qsTr("Sa")]
            Text {
                required property int index
                required property string modelData
                anchors.left: parent.left; anchors.leftMargin: 4 + index * 18.6; y: 23; width: 18; height: 12
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold
                font.variableAxes: Theme.axesFor(10, root.dark, 700)
                renderType: Text.NativeRendering
                color: root.calHdrInk
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 36; width: 134.5; height: 1; color: root.calDiv }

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
                anchors.left: parent.left; anchors.leftMargin: 4 + col * 18.6; y: 39 + row * 17.5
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
                    font.variableAxes: Theme.axesFor(10, root.dark, 400)
                    renderType: Text.NativeRendering
                    color: modelData.cur ? root.calDayInk : root.calOutInk
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (modelData.cur) root.day = modelData.d
                }
            }
        }
    }

    // Time field + stepper (disabled & greyed while automatic is on)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 372; y: 72; width: 85; height: 26; radius: 6
        color: root.pickerFill; border.width: 1; border.color: root.pickerBorder
        Text {
            anchors.centerIn: parent
            text: root.hour + ":" + (root.minute < 10 ? "0" : "") + root.minute + ":" + (root.second < 10 ? "0" : "") + root.second + " " + (root.pm ? qsTr("PM") : qsTr("AM"))
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: Theme.axesFor(13, root.dark, 400)
            renderType: Text.NativeRendering
            color: root.activeDateInk
        }
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 460; y: 73; width: 20; height: 24; radius: 5
        color: root.stepFill
        enabled: root.manualEnabled
        opacity: root.manualEnabled ? 1.0 : 0.45
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 2; y: 11.5; width: 16; height: 1; color: root.stepDiv }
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
            anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 12
            enabled: root.manualEnabled
            onClicked: root.stepMinute(1)
        }
        MouseArea {
            objectName: "dtManualTimeDown"
            anchors.left: parent.left; anchors.right: parent.right; y: 12; height: 12
            enabled: root.manualEnabled
            onClicked: root.stepMinute(-1)
        }
    }

    // Classic macOS Analog Clock (120x120 at x: 367, y: 122.5; outer Item mirrors column, inner dial stays physically LTR clockwise)
    Item {
        anchors.left: parent.left; anchors.leftMargin: 367; y: 122.5; width: 120; height: 120
        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

        // Clock face + bezel
        Canvas {
            id: clockFace
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = 60, cy = 60

                var grad = ctx.createLinearGradient(0, 0, 0, 120)
                grad.addColorStop(0.0, "#d2e8ee")
                grad.addColorStop(0.5, "#a7b4b8")
                grad.addColorStop(1.0, "#767574")
                ctx.fillStyle = grad
                ctx.beginPath()
                ctx.arc(cx, cy, 59.5, 0, Math.PI * 2)
                ctx.fill()

                ctx.fillStyle = "#fcfdfe"
                ctx.strokeStyle = "#9d9e9f"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.arc(cx, cy, 53.5, 0, Math.PI * 2)
                ctx.fill()
                ctx.stroke()
            }
        }

        // Crisp QML Text numerals 1..12 (matches Mac's 19px @2x cap height cleanly without Context2D font warnings)
        Repeater {
            model: 12
            Text {
                required property int index
                readonly property int num: index + 1
                readonly property real angle: (num - 3) * Math.PI / 6
                readonly property real radius: 44.5
                x: 60 + radius * Math.cos(angle) - width / 2
                y: 60 + radius * Math.sin(angle) - height / 2
                text: String(num)
                color: "#000000"
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.weight: Font.Normal
                renderType: Text.NativeRendering
            }
        }

        // AM / PM label inside clock face
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 70
            text: root.pm ? qsTr("PM") : qsTr("AM")
            color: "#989898"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Clock hands layered over numerals (3.0pt black hour & minute hands so 1.0pt red second hand sits cleanly centered inside minute hand at 12)
        Canvas {
            id: analogClock
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = 60, cy = 60

                // Hour hand (3.0pt = 6px @2x)
                var ha = ((root.hour % 12) + root.minute / 60.0 - 3) * Math.PI / 6
                ctx.strokeStyle = "#000000"
                ctx.lineWidth = 3.0
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(cx, cy)
                ctx.lineTo(cx + 31 * Math.cos(ha), cy + 31 * Math.sin(ha))
                ctx.stroke()

                // Minute hand (3.0pt = 6px @2x)
                var ma = (root.minute - 15) * Math.PI / 30
                ctx.lineWidth = 3.0
                ctx.beginPath()
                ctx.moveTo(cx, cy)
                ctx.lineTo(cx + 46 * Math.cos(ma), cy + 46 * Math.sin(ma))
                ctx.stroke()

                // Thin red second hand (1.0pt = 2px @2x, #ff3c31)
                var sa = (root.second - 15) * Math.PI / 30
                ctx.strokeStyle = "#ff3c31"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(cx - 5 * Math.cos(sa), cy - 5 * Math.sin(sa))
                ctx.lineTo(cx + 48 * Math.cos(sa), cy + 48 * Math.sin(sa))
                ctx.stroke()

                // Center pivot
                ctx.fillStyle = "#ff3c31"
                ctx.beginPath()
                ctx.arc(cx, cy, 2.2, 0, Math.PI * 2)
                ctx.fill()
            }
        }
        }
    }

    // Revert & Save buttons (hidden in locked/automatic nib state; Save disabled while automatic is unchanged)
    Rectangle {
        visible: !root.matchNib && (!root.automatic || root.isDirty)
        anchors.left: parent.left; anchors.leftMargin: 241.5; y: 265; width: 63.5; height: 24; radius: 6
        color: revertMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Revert")
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
            font.variableAxes: Theme.axesFor(13, root.dark, 400)
            renderType: Text.NativeRendering
        }
        MouseArea { id: revertMa; objectName: "dtManualRevertBtn"; anchors.fill: parent; onClicked: root.revertClicked() }
    }
    Rectangle {
        visible: !root.matchNib && (!root.automatic || root.isDirty)
        anchors.left: parent.left; anchors.leftMargin: 317; y: 265; width: 63.5; height: 24; radius: 6
        color: saveMa.pressed ? root.btnPress : root.btnFill
        enabled: root.canSave
        opacity: root.canSave ? 1.0 : 0.45
        Text {
            anchors.centerIn: parent
            text: qsTr("Save")
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
            font.variableAxes: Theme.axesFor(13, root.dark, 400)
            renderType: Text.NativeRendering
        }
        MouseArea { id: saveMa; objectName: "dtManualSaveBtn"; anchors.fill: parent; enabled: root.canSave; onClicked: root.saveClicked() }
    }

    // Bottom footer row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 30; y: 331; height: 15
        text: qsTr("To set date and time formats, use Language & Region preferences.")
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        font.variableAxes: Theme.axesFor(11, root.dark, 500)
        renderType: Text.NativeRendering
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 388; y: 328; width: 163; height: 20; radius: 5
        color: langMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Open Language & Region...")
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
            font.variableAxes: Theme.axesFor(11, root.dark, 400)
            renderType: Text.NativeRendering
        }
        MouseArea { id: langMa; objectName: "dtManualLangBtn"; anchors.fill: parent; onClicked: root.openLanguageRegionClicked() }
    }
}
