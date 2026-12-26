import QtQuick
import Ambrosia
import Settings

// General › Language & Region, as macOS 26 System Settings lays it out:
// Preferred Languages list, live date/number preview, Region, Calendar,
// Temperature (Celsius/Fahrenheit), Measurement system (Metric/US/UK),
// First day of week, Date format, Number format, List sort order, and Live Text.
Page {
    id: page

    readonly property string calendarKind: Preferences.all.regionCalendar ?? "gregorian"
    readonly property string temperatureUnit: Preferences.all.regionTemperature ?? "celsius"
    readonly property string measurementSystem: Preferences.all.regionMeasurement ?? "metric"
    readonly property string firstDayPref: Preferences.all.regionFirstDay ?? (Region.firstDay || "Sunday")
    readonly property string dateFormatPref: Preferences.all.regionDateFormat ?? (Region.dateFormat || "8/19/26")
    readonly property string numberFormatPref: Preferences.all.regionNumberFormat ?? (Region.numberFormat || "1,234,567.89")
    readonly property string sortOrderPref: Preferences.all.regionSortOrder ?? "universal"
    readonly property bool liveTextOn: Preferences.all.liveText ?? true
    readonly property string liveSampleLong: {
        const d = new Date(2026, 7, 19, 9, 41, 0);
        const h24 = Preferences.all.clock24 ?? false;
        const timeStr = Qt.formatTime(d, h24 ? "HH:mm" : "h:mm AP");
        if (calendarKind === "japanese") return "Reiwa 8, August 19 at " + timeStr;
        if (calendarKind === "buddhist") return "August 19, 2569 BE at " + timeStr;
        if (calendarKind === "iso8601") return "2026-W34-3 at " + timeStr;
        return "Wednesday, August 19, 2026 at " + timeStr;
    }
    readonly property string liveSampleShort: {
        const num = numberFormatPref || Region.sampleNumbers || "1,234,567.89";
        const dt = dateFormatPref || Region.sampleShort || "8/19/26";
        return dt + "   " + num;
    }

    PickList {
        heading: qsTr("Preferred Languages")
        minRows: 2
        bottomPad: 9
        items: Region.languages
        canRemove: Region.languages.length > 1
        onAddRequested: chooser.open = true
        onRemoveRequested: (value) => Region.removeLanguage(value)
    }

    Box {
        Item {
            width: parent.width
            height: 49.5
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 2
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: page.liveSampleLong
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: page.liveSampleShort
                }
            }
        }
        FormRow {
            height: 40.5
            contentOffset: -2
            label: qsTr("Region")
            PopUpButton {
                items: Region.regions
                current: Region.region
                onChosen: (value) => Region.setRegion(value)
            }
        }
        FormRow {
            height: 37
            label: qsTr("Calendar")
            PopUpButton {
                items: [
                    { text: qsTr("Gregorian"), value: "gregorian" },
                    { text: qsTr("Japanese"), value: "japanese" },
                    { text: qsTr("Buddhist"), value: "buddhist" },
                    { text: qsTr("ISO 8601"), value: "iso8601" },
                ]
                current: page.calendarKind
                onChosen: (value) => Preferences.set("regionCalendar", value)
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Temperature")
            Row {
                spacing: 16
                RadioRow {
                    text: qsTr("Celsius (°C)")
                    checked: page.temperatureUnit !== "fahrenheit"
                    onClicked: Preferences.set("regionTemperature", "celsius")
                }
                RadioRow {
                    text: qsTr("Fahrenheit (°F)")
                    checked: page.temperatureUnit === "fahrenheit"
                    onClicked: Preferences.set("regionTemperature", "fahrenheit")
                }
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Measurement system")
            Row {
                spacing: 15.5
                RadioRow {
                    text: qsTr("Metric")
                    checked: page.measurementSystem === "metric"
                    onClicked: Preferences.set("regionMeasurement", "metric")
                }
                RadioRow {
                    text: qsTr("US")
                    checked: page.measurementSystem === "us"
                    onClicked: Preferences.set("regionMeasurement", "us")
                }
                RadioRow {
                    text: qsTr("UK")
                    checked: page.measurementSystem === "uk"
                    onClicked: Preferences.set("regionMeasurement", "uk")
                }
            }
        }
        FormRow {
            height: 37
            label: qsTr("First day of week")
            PopUpButton {
                items: [
                    { text: qsTr("Sunday"), value: "Sunday" },
                    { text: qsTr("Monday"), value: "Monday" },
                    { text: qsTr("Tuesday"), value: "Tuesday" },
                    { text: qsTr("Wednesday"), value: "Wednesday" },
                    { text: qsTr("Thursday"), value: "Thursday" },
                    { text: qsTr("Friday"), value: "Friday" },
                    { text: qsTr("Saturday"), value: "Saturday" },
                ]
                current: page.firstDayPref
                onChosen: (value) => Preferences.set("regionFirstDay", value)
            }
        }
        FormRow {
            height: 37.5
            label: qsTr("Date format")
            PopUpButton {
                items: [
                    { text: "8/19/26", value: "8/19/26" },
                    { text: "19/8/26", value: "19/8/26" },
                    { text: "2026-08-19", value: "2026-08-19" },
                    { text: "19.08.2026", value: "19.08.2026" },
                ]
                current: page.dateFormatPref
                onChosen: (value) => Preferences.set("regionDateFormat", value)
            }
        }
        FormRow {
            height: 37
            label: qsTr("Number format")
            PopUpButton {
                items: [
                    { text: "1,234,567.89", value: "1,234,567.89" },
                    { text: "1 234 567,89", value: "1 234 567,89" },
                    { text: "1.234.567,89", value: "1.234.567,89" },
                ]
                current: page.numberFormatPref
                onChosen: (value) => Preferences.set("regionNumberFormat", value)
            }
        }
        FormRow {
            height: 37.5
            label: qsTr("List sort order")
            PopUpButton {
                items: [
                    { text: qsTr("Universal"), value: "universal" },
                    { text: qsTr("English"), value: "english" },
                    { text: qsTr("Standard"), value: "standard" },
                ]
                current: page.sortOrderPref
                onChosen: (value) => Preferences.set("regionSortOrder", value)
            }
        }
    }

    Box {
        FormRow {
            height: 50.5
            contentOffset: 0.5
            firstLine: Look.switchHeight
            label: qsTr("Live Text")
            description: qsTr("Select text in images to copy or take action.")
            Switch {
                checked: page.liveTextOn
                onToggled: Preferences.set("liveText", !page.liveTextOn)
            }
        }
    }

    Label {
        x: Look.boxPadding
        width: Look.boxWidth - 2 * x
        wrapMode: Text.WordWrap
        style: Theme.text.caption
        color: Theme.color.label.secondary
        text: qsTr("Changes take effect the next time you log in.")
    }

    ChooserSheet {
        id: chooser
        settings: page.settings
        title: qsTr("Select a preferred language to add")
        items: Region.available
        onPicked: (value) => Region.addLanguage(value)
    }
}
