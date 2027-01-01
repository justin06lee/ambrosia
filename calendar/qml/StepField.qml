import QtQuick
import Ambrosia
import Calendar

// A date or a time in a field, as a Mac's stepper field has one: its
// parts stand side by side (the month, the day and the year in the
// place's order; the hour, the minutes and, with a twelve-hour clock, AM
// or PM); a click or the arrows left and right choose one, the arrows up
// and down step it, and digits typed go into it. It says what it was
// changed to; whoever owns the date sets `value` ("2026-12-10", "09:30").
Rectangle {
    id: field

    property string kind: "date"
    property string value
    property int textSize: 12
    property bool plainSlash: false
    signal edited(string value)

    // The chosen part, and the digits typed into it so far.
    property int at: 0
    property string typed: ""
    readonly property var numbers: value.split(kind === "date" ? "-" : ":").map(Number)
    readonly property bool good: numbers.length === (kind === "date" ? 3 : 2) && !numbers.some(isNaN)
    readonly property var segments: {
        if (!good)
            return [];
        if (kind === "date") {
            const month = { what: "month", text: String(numbers[1]) }, day = { what: "day", text: String(numbers[2]) };
            return (App.dayFirst ? [day, month] : [month, day]).concat([{ what: "year", text: String(numbers[0]) }]);
        }
        const hour = numbers[0];
        const parts = [{ what: "hour", text: App.hour24 ? two(hour) : String(hour % 12 === 0 ? 12 : hour % 12) }, { what: "minute", text: two(numbers[1]) }];
        return App.hour24 ? parts : parts.concat([{ what: "half", text: hour < 12 ? qsTr("AM") : qsTr("PM") }]);
    }

    function two(n) {
        return (n < 10 ? "0" : "") + n;
    }
    function daysIn(year, month) {
        return new Date(year, month, 0).getDate();
    }
    function wrap(n, low, high) {
        const span = high - low + 1;
        return low + ((((n - low) % span) + span) % span);
    }
    function put(what, n) {
        if (kind === "date") {
            let [year, month, day] = numbers;
            if (what === "year")
                year = Math.max(1, Math.min(9999, n));
            else if (what === "month")
                month = wrap(n, 1, 12);
            else
                day = wrap(n, 1, daysIn(year, month));
            day = Math.min(day, daysIn(year, month));
            edited(String(year).padStart(4, "0") + "-" + two(month) + "-" + two(day));
        } else {
            let [hour, minute] = numbers;
            if (what === "hour")
                hour = wrap(n, 0, 23);
            else if (what === "minute")
                minute = wrap(n, 0, 59);
            else
                hour = wrap(hour + 12, 0, 23);
            edited(two(hour) + ":" + two(minute));
        }
    }
    function step(by) {
        const what = segments[at]?.what;
        if (what === undefined)
            return;
        typed = "";
        const index = { year: 0, month: 1, day: 2, hour: 0, minute: 1 }[what];
        put(what, what === "half" ? 0 : numbers[index] + by);
    }
    function type(digit) {
        const what = segments[at]?.what;
        if (what === undefined || what === "half")
            return;
        const most = { year: 9999, month: 12, day: 31, hour: App.hour24 ? 23 : 12, minute: 59 }[what];
        typed += digit;
        if (Number(typed) > most)
            typed = digit;
        const n = Number(typed);
        // A year is taken whole; the rest as they are typed.
        const whole = what === "year" ? typed.length >= 4 : typed.length >= 2 || n * 10 > most;
        if (what === "year") {
            if (whole)
                put(what, n);
        } else if (what === "hour" && !App.hour24) {
            if (n > 0)
                put(what, (n % 12) + (numbers[0] >= 12 ? 12 : 0));
        } else if (n > 0 || what === "minute" || what === "hour") {
            put(what, n);
        }
        if (whole) {
            typed = "";
            if (at < segments.length - 1)
                at += 1;
        }
    }

    implicitWidth: row.implicitWidth + 12
    height: 20
    radius: 5
    color: Look.field
    border.width: 1
    border.color: activeFocus ? "transparent" : Look.fieldRim

    Rectangle {
        visible: field.activeFocus
        anchors.fill: parent
        anchors.margins: -2.5
        radius: field.radius + 2.5
        color: "transparent"
        border.width: 2.5
        border.color: Look.focusRing
    }
    activeFocusOnTab: true
    Accessible.role: Accessible.EditableText
    Accessible.name: kind === "date" ? qsTr("Date") : qsTr("Time")
    Accessible.description: value
    onActiveFocusChanged: typed = ""

    Keys.onPressed: (event) => {
        const last = segments.length - 1;
        switch (event.key) {
        case Qt.Key_Left: at = Math.max(0, at - 1); typed = ""; break;
        case Qt.Key_Right: at = Math.min(last, at + 1); typed = ""; break;
        case Qt.Key_Up: step(1); break;
        case Qt.Key_Down: step(-1); break;
        case Qt.Key_Tab:
            if (at >= last)
                return;
            at += 1;
            typed = "";
            break;
        case Qt.Key_Backtab:
            if (at <= 0)
                return;
            at -= 1;
            typed = "";
            break;
        case Qt.Key_Slash:
        case Qt.Key_Colon:
        case Qt.Key_Period:
        case Qt.Key_Minus:
            at = Math.min(last, at + 1);
            typed = "";
            break;
        case Qt.Key_A:
        case Qt.Key_P:
            if (segments[at]?.what !== "half" || (event.key === Qt.Key_P) === (numbers[0] >= 12))
                return;
            put("half", 0);
            break;
        default:
            if (event.text.length !== 1 || event.text < "0" || event.text > "9")
                return;
            type(event.text);
        }
        event.accepted = true;
    }

    Row {
        id: row
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: field.segments
            Row {
                id: part
                required property var modelData
                required property int index
                Label {
                    visible: part.index > 0
                    text: part.modelData.what === "half" ? " " : field.kind === "date" ? "/" : ":"
                    font.pixelSize: field.textSize
                    color: field.plainSlash ? Look.text : Look.second
                }
                Rectangle {
                    width: words.implicitWidth + (field.plainSlash ? 2 : 4)
                    height: field.textSize + 4
                    radius: 3
                    color: field.activeFocus && field.at === part.index ? Look.selection : "transparent"
                    Label {
                        id: words
                        anchors.centerIn: parent
                        // (A year half typed shows as far as it is.)
                        text: field.at === part.index && field.typed !== "" && part.modelData.what === "year" ? field.typed : part.modelData.text
                        font.pixelSize: field.textSize
                        color: Look.text
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -2
                        onPressed: {
                            field.at = part.index;
                            field.typed = "";
                            field.forceActiveFocus();
                        }
                    }
                }
            }
        }
    }
}
