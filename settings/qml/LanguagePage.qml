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
    readonly property var regionFormats: ({
        KR: { tz: "GMT+9", currency: "₩", zeroDec: true },
        JP: { tz: "GMT+9", currency: "¥", zeroDec: true },
        US: { tz: "GMT-5", currency: "$", zeroDec: false },
        CA: { tz: "GMT-5", currency: "$", zeroDec: false },
        GB: { tz: "GMT+0", currency: "£", zeroDec: false },
        DE: { tz: "GMT+1", currency: "€", zeroDec: false },
        FR: { tz: "GMT+1", currency: "€", zeroDec: false },
        AU: { tz: "GMT+10", currency: "$", zeroDec: false },
        CN: { tz: "GMT+8", currency: "¥", zeroDec: false },
    })
    readonly property var activeRegionMeta: regionFormats[Region.region] ?? { tz: "GMT+0", currency: "$", zeroDec: false }
    readonly property string liveSampleLong: {
        const d = new Date(2026, 11, 20, 1, 46, 56);
        const h24 = Preferences.all.clock24 ?? false;
        const timeStr = h24 ? Qt.formatTime(d, "HH:mm:ss") : Qt.formatTime(d, "h:mm:ss") + "\u202F" + Qt.formatTime(d, "AP");
        const tz = activeRegionMeta.tz;
        if (calendarKind === "japanese") return "Reiwa 8, December 20 at " + timeStr + " " + tz;
        if (calendarKind === "buddhist") return "December 20, 2569 BE at " + timeStr + " " + tz;
        if (calendarKind === "iso8601") return "2026-W51-7 at " + timeStr + " " + tz;
        return "Sunday, December 20, 2026 at " + timeStr + " " + tz;
    }
    readonly property string liveSampleDate: {
        const h24 = Preferences.all.clock24 ?? false;
        const d = new Date(2026, 11, 20, 1, 46, 0);
        const shortTime = h24 ? Qt.formatTime(d, "HH:mm") : Qt.formatTime(d, "h:mm") + "\u202F" + Qt.formatTime(d, "AP");
        let dateStr = "12/20/26";
        if (dateFormatPref === "19/8/26") dateStr = "20/12/26";
        else if (dateFormatPref === "2026-08-19") dateStr = "2026-12-20";
        else if (dateFormatPref === "19.08.2026") dateStr = "20.12.2026";
        return dateStr + ", " + shortTime;
    }
    readonly property string liveSampleCurrency: {
        const grp = numberFormatPref.startsWith("1 ") ? " " : (numberFormatPref.startsWith("1.") ? "." : ",");
        const dec = numberFormatPref.endsWith(",89") ? "," : ".";
        return activeRegionMeta.currency + (activeRegionMeta.zeroDec ? ("12" + grp + "346") : ("12" + grp + "345" + dec + "67"));
    }
    readonly property string liveSampleNumber: {
        const grp = numberFormatPref.startsWith("1 ") ? " " : (numberFormatPref.startsWith("1.") ? "." : ",");
        const dec = numberFormatPref.endsWith(",89") ? "," : ".";
        return "4" + grp + "567" + dec + "89";
    }

    PickList {
        heading: qsTr("Preferred Languages")
        minRows: 2
        bottomPad: 8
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
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 15.5
                    Label {
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                        text: page.liveSampleDate
                    }
                    Label {
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                        text: page.liveSampleCurrency
                    }
                    Label {
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                        text: page.liveSampleNumber
                    }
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
            descriptionSize: 10
            descriptionGap: 1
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

    Sheet {
        id: chooser
        objectName: "addLangSheetHost"
        settings: page.settings
        sheetWidth: 515
        chromeless: true
        onAccepted: addLangDialog.submit()
        AddPreferredLanguageSheet {
            id: addLangDialog
            objectName: "addPreferredLanguageSheet"
            hostedInSheet: true
            dark: Look.dark
            items: Region.available
            onLanguageAdded: (code) => {
                Region.addLanguage(code);
                chooser.close();
            }
            onCancelled: chooser.close()
        }
    }
}
