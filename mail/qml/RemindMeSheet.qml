import QtQuick
import Ambrosia
import Mail

// Mail Remind Me / Send Later graphical date & time picker sheet
// (367x327 pt, measured offscreen from macOS 27.3 Mail.app
// DatePickerViewController.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property string title: qsTr("Remind Me")
    property string subtitle: qsTr("Set a reminder for when Mail should remind you to reply to this message.")
    property int year: 2026
    property int month: 12          // 1..12
    property int selectedDay: 3
    property int todayYear: 2026
    property int todayMonth: 12
    property int todayDay: 21
    property int hour12: 12         // 1..12
    property int minute: 52         // 0..59
    property bool isPM: true
    property string confirmLabel: qsTr("Schedule")
    property bool showRemove: true
    property bool disallowPast: false
    property double minEpochMs: 0
    property string validationError: ""
    readonly property double selectedEpochMs: {
        const h24 = (hour12 % 12) + (isPM ? 12 : 0);
        return new Date(year, month - 1, selectedDay, h24, minute, 0, 0).getTime();
    }
    readonly property bool isPastSelection: disallowPast && selectedEpochMs <= (minEpochMs > 0 ? minEpochMs : Date.now())
    readonly property bool canSchedule: !isPastSelection

    onSelectedEpochMsChanged: {
        const past = disallowPast && selectedEpochMs <= (minEpochMs > 0 ? minEpochMs : Date.now());
        if (past)
            validationError = qsTr("Choose a future date and time.");
        else if (validationError !== "")
            validationError = "";
    }
    onIsPastSelectionChanged: {
        if (isPastSelection)
            validationError = qsTr("Choose a future date and time.");
        else if (validationError !== "")
            validationError = "";
    }

    function attemptSchedule() {
        if (disallowPast && selectedEpochMs <= (minEpochMs > 0 ? minEpochMs : Date.now())) {
            validationError = qsTr("Choose a future date and time.");
            return false;
        }
        validationError = "";
        scheduled(year, month, selectedDay, hour12, minute, isPM);
        return true;
    }

    signal scheduled(int year, int month, int day, int hour12, int minute, bool isPM)
    signal removed()
    signal cancelled()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    implicitWidth: 367
    implicitHeight: 327
    focus: visible

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#323131" : "#efefef")
    readonly property color calBg: dark ? "#2f2f2f" : "#ffffff"
    readonly property color calTopRim: dark ? "#414040" : "#e9e9e9"
    readonly property color calBotRim: dark ? "#5d5b5b" : "#c8c8c8"
    readonly property color calHeaderInk: dark ? "#e5e5e5" : "#303030"
    readonly property color calWeekdayInk: dark ? "#9a9a9a" : "#7f7f7f"
    readonly property color calDimInk: dark ? "#767676" : "#a8a8a8"
    readonly property color calSelFill: dark ? "#464646" : "#dcdcdc"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color primaryBtnBg: activeControls ? "#0175e3" : btnBg
    readonly property color primaryBtnInk: activeControls ? "#ffffff" : btnInk
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color stepDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepArrow: dark ? "#e5e5e5" : "#262626"

    readonly property var monthNames: [qsTr("Jan"), qsTr("Feb"), qsTr("Mar"), qsTr("Apr"), qsTr("May"), qsTr("Jun"), qsTr("Jul"), qsTr("Aug"), qsTr("Sep"), qsTr("Oct"), qsTr("Nov"), qsTr("Dec")]
    readonly property var weekdays: [qsTr("Su"), qsTr("Mo"), qsTr("Tu"), qsTr("We"), qsTr("Th"), qsTr("Fr"), qsTr("Sa")]

    function pad2Space(n) { return n < 10 ? (" " + n) : ("" + n); }
    function pad2Zero(n) { return n < 10 ? ("0" + n) : ("" + n); }
    function daysInMonth(y, m) { return new Date(y, m, 0).getDate(); }
    function firstWeekday(y, m) { return new Date(y, m - 1, 1).getDay(); }

    readonly property var calendarCells: {
        var cells = [];
        var first = firstWeekday(year, month);
        var curDays = daysInMonth(year, month);
        var prevM = month === 1 ? 12 : month - 1;
        var prevY = month === 1 ? year - 1 : year;
        var prevDays = daysInMonth(prevY, prevM);
        for (var i = first - 1; i >= 0; i--) {
            cells.push({ day: prevDays - i, inMonth: false });
        }
        for (var d = 1; d <= curDays; d++) {
            cells.push({ day: d, inMonth: true });
        }
        var nextDay = 1;
        while (cells.length < 42) {
            cells.push({ day: nextDay++, inMonth: false });
        }
        return cells;
    }

    function stepMonth(delta) {
        var m = month + delta;
        var y = year;
        if (m < 1) { m = 12; y -= 1; }
        else if (m > 12) { m = 1; y += 1; }
        year = y; month = m;
        var maxD = daysInMonth(year, month);
        if (selectedDay > maxD) selectedDay = maxD;
    }

    function stepDay(delta) {
        var d = new Date(year, month - 1, selectedDay + delta);
        year = d.getFullYear();
        month = d.getMonth() + 1;
        selectedDay = d.getDate();
    }

    function stepMinute(delta) {
        var total = ((hour12 % 12) + (isPM ? 12 : 0)) * 60 + minute + delta;
        total = ((total % 1440) + 1440) % 1440;
        var h24 = Math.floor(total / 60);
        minute = total % 60;
        isPM = h24 >= 12;
        var h12 = h24 % 12;
        hour12 = h12 === 0 ? 12 : h12;
    }

    component StepperControl: Rectangle {
        id: st
        signal stepped(int delta)
        width: 20; height: 24
        radius: 6
        color: root.btnBg

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 3; anchors.rightMargin: 3
            y: 11.5; height: 1
            color: root.stepDiv
        }

        Canvas {
            anchors.fill: parent
            property color arrowColor: root.stepArrow
            onArrowColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = arrowColor;
                ctx.lineWidth = 1.3;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(6.5, 7.5); ctx.lineTo(10, 4.3); ctx.lineTo(13.5, 7.5);
                ctx.moveTo(6.5, 16.5); ctx.lineTo(10, 19.7); ctx.lineTo(13.5, 16.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 12
            onClicked: st.stepped(1)
        }
        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 12
            onClicked: st.stepped(-1)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Title
        Text {
            anchors.left: parent.left; anchors.leftMargin: 36; y: 28.5
            horizontalAlignment: Text.AlignLeft
            text: root.title
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark, 700)
            renderType: Text.NativeRendering
        }

        // Subtitle
        Text {
            anchors.left: parent.left; anchors.leftMargin: 36; y: 47.5
            width: 295
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.WordWrap
            text: root.subtitle
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, root.dark)
            renderType: Text.NativeRendering
        }

        // Date text field (53.5, 84, 80x26, r=6)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 53.5; y: 84
            width: 80; height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            Rectangle {
                visible: root.dark
                anchors.fill: parent; anchors.margins: 1; radius: 5
                color: "transparent"; border.width: 2; border.color: "#191919"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.month + (root.selectedDay < 10 ? "/   " : "/") + root.selectedDay + "/" + root.year
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, root.dark)
                renderType: Text.NativeRendering
            }
        }

        StepperControl {
            objectName: "dateStepper"
            anchors.left: parent.left; anchors.leftMargin: 136.5; y: 85
            onStepped: (d) => root.stepDay(d)
        }

        // Time text field (219.5, 84, 65x26, r=6)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 219.5; y: 84
            width: 65; height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            Rectangle {
                visible: root.dark
                anchors.fill: parent; anchors.margins: 1; radius: 5
                color: "transparent"; border.width: 2; border.color: "#191919"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.hour12 + ":" + root.pad2Zero(root.minute) + "\u202F" + (root.isPM ? qsTr("PM") : qsTr("AM"))
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, root.dark)
                renderType: Text.NativeRendering
            }
        }

        StepperControl {
            objectName: "timeStepper"
            anchors.left: parent.left; anchors.leftMargin: 287.5; y: 85
            onStepped: (d) => root.stepMinute(d)
        }

        // Graphical Month Calendar (Dark: 37, 116, 136.5x146; Light: 36.5, 115.5, 137.5x147.5)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: root.dark ? 37 : 36.5
            y: root.dark ? 116 : 115.5
            width: root.dark ? 136.5 : 137.5
            height: root.dark ? 146 : 147.5
            color: root.calBg

            // Exact 0.5pt outer + inner borders matching AppKit graphical NSDatePicker
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 0.5; color: root.dark ? "#413f3f" : "#ebebeb" }
            Rectangle { visible: root.dark; anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 0.5; anchors.rightMargin: 0.5; y: 0.5; height: 0.5; color: "#2c2a2a" }
            Rectangle { anchors.left: parent.left; y: 0.5; width: 0.5; height: parent.height - 1; color: root.dark ? "#393838" : "#ebebeb" }
            Rectangle { visible: root.dark; anchors.left: parent.left; anchors.leftMargin: 0.5; y: 1; width: 0.5; height: parent.height - 2; color: "#2f2d2d" }
            Rectangle { anchors.right: parent.right; y: 0.5; width: 0.5; height: parent.height - 1; color: root.dark ? "#393838" : "#ebebeb" }
            Rectangle { visible: root.dark; anchors.right: parent.right; anchors.rightMargin: 0.5; y: 1; width: 0.5; height: parent.height - 2; color: "#2f2d2d" }
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: parent.height - 1; height: 0.5; color: root.dark ? "#3f3e3e" : "#c2c2c2" }
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: parent.height - 0.5; height: 0.5; color: root.dark ? "#5d5b5b" : "#e0e0e0" }

            // Month header + navigation
            Text {
                anchors.left: parent.left; anchors.leftMargin: 3; y: 1.5
                horizontalAlignment: Text.AlignLeft
                text: qsTr("%1 %2").arg(root.monthNames[root.month - 1]).arg(root.year)
                color: root.calHeaderInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 700
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, root.dark, 700)
                renderType: Text.NativeRendering
            }

            // Prev / Today / Next mini arrows (outer Item mirrors to trailing edge; inner Canvas keeps hit areas physically aligned)
            Item {
                anchors.right: parent.right
                anchors.rightMargin: 5
                y: 4
                width: 35.5; height: 11
                Canvas {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    property color glyphColor: root.calWeekdayInk
                    onGlyphColorChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.fillStyle = glyphColor;
                        // Left triangle
                        ctx.beginPath();
                        ctx.moveTo(0.5, 5.5); ctx.lineTo(6.5, 2.0); ctx.lineTo(6.5, 9.0);
                        ctx.closePath(); ctx.fill();
                        // Center dot
                        ctx.beginPath();
                        ctx.arc(17.75, 5.5, 3.3, 0, Math.PI * 2);
                        ctx.fill();
                        // Right triangle
                        ctx.beginPath();
                        ctx.moveTo(35.0, 5.5); ctx.lineTo(29.0, 2.0); ctx.lineTo(29.0, 9.0);
                        ctx.closePath(); ctx.fill();
                    }
                    MouseArea { objectName: "prevMonthBtn"; anchors.left: parent.left; y: 0; width: 11; height: 11; onClicked: root.stepMonth(Theme.isRtl ? 1 : -1) }
                    MouseArea { objectName: "todayBtn"; anchors.left: parent.left; anchors.leftMargin: 11; y: 0; width: 13; height: 11; onClicked: { root.year = root.todayYear; root.month = root.todayMonth; root.selectedDay = root.todayDay; } }
                    MouseArea { objectName: "nextMonthBtn"; anchors.left: parent.left; anchors.leftMargin: 24; y: 0; width: 11.5; height: 11; onClicked: root.stepMonth(Theme.isRtl ? -1 : 1) }
                }
            }

            // Weekday row
            Row {
                anchors.left: parent.left; anchors.leftMargin: 4; y: 21.5
                Repeater {
                    model: root.weekdays
                    delegate: Item {
                        required property string modelData
                        width: 18.5; height: 14
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: root.calWeekdayInk
                            font.family: Theme.uiFont
                            font.pixelSize: 10
                            font.weight: 700
                            font.letterSpacing: Theme.trackingFor(10, text)
                            font.variableAxes: Theme.axesFor(10, root.dark, 700)
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }

            // Weekday hairline
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 3; anchors.rightMargin: 3
                y: 36.5; height: 1
                color: root.dark ? "#464646" : "#e9e9e9"
            }

            // 6x7 day grid
            Grid {
                anchors.left: parent.left; anchors.leftMargin: 4; y: 38
                columns: 7
                Repeater {
                    model: root.calendarCells
                    delegate: Item {
                        required property var modelData
                        objectName: modelData.inMonth ? ("calDay_" + modelData.day) : ""
                        readonly property bool isSel: modelData.inMonth && modelData.day === root.selectedDay
                        readonly property bool isToday: modelData.inMonth && root.year === root.todayYear && root.month === root.todayMonth && modelData.day === root.todayDay
                        width: 18.5; height: 18

                        Rectangle {
                            visible: isSel
                            anchors.fill: parent
                            anchors.leftMargin: -0.25
                            anchors.rightMargin: -0.25
                            anchors.topMargin: 0.5
                            anchors.bottomMargin: 1.5
                            radius: 3
                            color: root.calSelFill
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 2.5
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -0.5
                            text: modelData.day
                            color: isToday ? root.accentBlue : (modelData.inMonth ? root.btnInk : root.calDimInk)
                            font.family: Theme.uiFont
                            font.pixelSize: 10
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(10, text)
                            font.variableAxes: Theme.axesFor(10, root.dark)
                            renderType: Text.NativeRendering
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData.inMonth
                            onClicked: root.selectedDay = modelData.day
                        }
                    }
                }
            }
        }

        // Graphical Analog Clock (204.5, 127.5, 120x120; outer position mirrors, inner dial stays physically clockwise)
        Item {
            objectName: "clockFace"
            anchors.left: parent.left; anchors.leftMargin: 204.5; y: 127.5
            width: 120; height: 120
            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                function updateFromPoint(mx, my) {
                    var dx = mx - 60;
                    var dy = my - 60;
                    if (dx * dx + dy * dy < 36)
                        return;
                    var deg = Math.atan2(dy, dx) * 180 / Math.PI + 90;
                    if (deg < 0) deg += 360;
                    var nextMin = Math.round(deg / 6) % 60;
                    var prevMin = root.minute;
                    // Wrap hour cleanly when dragging across 12 o'clock
                    if (prevMin > 45 && nextMin < 15)
                        root.stepMinute((60 - prevMin) + nextMin);
                    else if (prevMin < 15 && nextMin > 45)
                        root.stepMinute(-(prevMin + (60 - nextMin)));
                    else
                        root.minute = nextMin;
                }
                onPressed: (mouse) => updateFromPoint(mouse.x, mouse.y)
                onPositionChanged: (mouse) => { if (pressed) updateFromPoint(mouse.x, mouse.y); }
            }

            Canvas {
                id: clockCanvas
                anchors.fill: parent
                property int hVal: root.hour12
                property int mVal: root.minute
                onHValChanged: requestPaint()
                onMValChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    var cx = 60, cy = 60;

                    // Outer metallic bezel ring (r=59.5)
                    var grad = ctx.createLinearGradient(0, 0, 0, 120);
                    grad.addColorStop(0.0, "#d1e7ed");
                    grad.addColorStop(0.5, "#a7afb3");
                    grad.addColorStop(1.0, "#767574");
                    ctx.fillStyle = grad;
                    ctx.beginPath();
                    ctx.arc(cx, cy, 59.5, 0, Math.PI * 2);
                    ctx.fill();

                    // Inner subtle shadow ring (r=54.5)
                    var sGrad = ctx.createLinearGradient(0, 5, 0, 115);
                    sGrad.addColorStop(0.0, "#929394");
                    sGrad.addColorStop(0.2, "#dadbdc");
                    sGrad.addColorStop(1.0, "#e6e7e8");
                    ctx.fillStyle = sGrad;
                    ctx.beginPath();
                    ctx.arc(cx, cy, 54.5, 0, Math.PI * 2);
                    ctx.fill();

                    // White clock face (r=52)
                    ctx.fillStyle = "#fcfdfe";
                    ctx.beginPath();
                    ctx.arc(cx, cy, 52, 0, Math.PI * 2);
                    ctx.fill();

                    // Hour hand
                    var hAng = (((hVal % 12) + mVal / 60.0) * 30 - 90) * Math.PI / 180;
                    ctx.strokeStyle = "#000000";
                    ctx.lineWidth = 3.2;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.moveTo(cx, cy);
                    ctx.lineTo(cx + Math.cos(hAng) * 33, cy + Math.sin(hAng) * 33);
                    ctx.stroke();

                    // Minute hand
                    var mAng = (mVal * 6 - 90) * Math.PI / 180;
                    ctx.lineWidth = 3.0;
                    ctx.beginPath();
                    ctx.moveTo(cx, cy);
                    ctx.lineTo(cx + Math.cos(mAng) * 48.5, cy + Math.sin(mAng) * 48.5);
                    ctx.stroke();

                    // Center pin
                    ctx.fillStyle = "#000000";
                    ctx.beginPath();
                    ctx.arc(cx, cy, 3.2, 0, Math.PI * 2);
                    ctx.fill();
                }
            }

            Repeater {
                model: 12
                delegate: Text {
                    required property int index
                    readonly property int num: index + 1
                    readonly property real ang: (num * 30 - 90) * Math.PI / 180
                    x: parent.width / 2 + Math.cos(ang) * 44.5 - implicitWidth / 2
                    y: parent.height / 2 + Math.sin(ang) * 43.5 - implicitHeight / 2
                    text: "" + num
                    color: "#000000"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, false)
                    renderType: Text.NativeRendering
                }
            }

            Text {
                objectName: "ampmToggle"
                anchors.horizontalCenter: parent.horizontalCenter
                y: 69
                text: root.isPM ? qsTr("PM") : qsTr("AM")
                color: "#9a9a9a"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, false, 500)
                renderType: Text.NativeRendering
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.isPM = !root.isPM
                }
            }
            }
        }

        // Remove button (36, 283, 72.5x24, r=6)
        Rectangle {
            objectName: "removeBtn"
            visible: root.showRemove
            anchors.left: parent.left; anchors.leftMargin: 36; y: 283
            width: 72.5; height: 24
            radius: 6
            color: remMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Remove")
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, root.dark)
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: remMa
                anchors.fill: parent
                onClicked: root.removed()
            }
        }

        // Cancel button (182.5, 283, 66x24, r=6)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left; anchors.leftMargin: 182.5; y: 283
            width: 66; height: 24
            radius: 6
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#017aff" : root.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; root.cancelled(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; root.cancelled(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; root.cancelled(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, root.dark)
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // Validation hint when past time is blocked
        Text {
            objectName: "pastErrorLabel"
            visible: root.validationError !== ""
            anchors.left: parent.left; anchors.leftMargin: 36; y: 264; width: 301; height: 14
            text: root.validationError
            textFormat: Text.PlainText
            color: root.dark ? "#ff6961" : "#d70015"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, root.dark)
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
        }

        // Schedule button (256.5, 283, 80.5x24, r=5.5)
        Rectangle {
            objectName: "scheduleBtn"
            anchors.left: parent.left; anchors.leftMargin: 256.5; y: 283
            width: 80.5; height: 24
            radius: 5.5
            enabled: root.canSchedule
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: root.confirmLabel || qsTr("Schedule")
            opacity: root.canSchedule ? 1.0 : 0.45
            color: schedMa.pressed && root.canSchedule ? (root.activeControls ? "#0060c0" : root.btnPressed) : root.primaryBtnBg
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#93b3f7" : root.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; root.attemptSchedule(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; root.attemptSchedule(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; root.attemptSchedule(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.confirmLabel
                color: root.primaryBtnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, true, 500)
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: schedMa
                anchors.fill: parent
                onClicked: root.attemptSchedule()
            }
        }
    }

    FocusTrap {
        active: root.visible
        target: root
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.cancelled(); }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.attemptSchedule(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.attemptSchedule(); }
    Keys.onLeftPressed: root.stepDay(-1)
    Keys.onRightPressed: root.stepDay(1)
    Keys.onUpPressed: root.stepMinute(1)
    Keys.onDownPressed: root.stepMinute(-1)
}
