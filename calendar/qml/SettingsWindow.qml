import QtQuick
import QtQuick.Window
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar's Settings, from the Calendar menu or ⌘,: the kit's window
// calibrated to macOS 27.3 Golden Gate Calendar Settings (Dark & Light 2× Retina):
// 4 toolbar tabs (General 629×646, Accounts 537×380, Alerts 537×479,
// Advanced 537×426) with Calendar's red accent (#ff484a / #fa373b) on the
// active tab and checkboxes, section rules, rounded group box on Alerts,
// and bottom-right Help circle.
PreferencesWindow {
    id: settings

    wide: tabs[current]?.wide ?? 537
    title: tabs[current]?.title ?? qsTr("Settings")
    hairline: dark ? "#383636" : "#e5e5e5"
    accent: Look.red
    iconScale: 0.85
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color boxFill: dark ? "#2e2d2c" : "#f7f7f7"
    readonly property color groundPopup: dark ? "#383737" : "#ebebeb"
    readonly property color cardPopup: dark ? "#41403f" : "#e4e4e4"
    readonly property color disabledPopup: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color checkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color checkAccent: dark ? "#ff484a" : "#fa373b"
    readonly property color linkBlue: Theme.accentName === "blue" ? (dark ? "#188cff" : "#007aff") : Theme.accent.bg

    tabs: [
        { title: qsTr("General"), glyph: "gear", wide: 629, page: general },
        { title: qsTr("Accounts"), glyph: "accounts", wide: 537, page: accounts },
        // (A bell, drawn here in the kit's 24 box.)
        { title: qsTr("Alerts"), glyph: { width: 1.4, stroke: "M12 4.6a4.7 4.7 0 0 0-4.7 4.7v3.2l-1.6 2.9a.7.7 0 0 0 .6 1.05h11.4a.7.7 0 0 0 .6-1.05l-1.6-2.9V9.3A4.7 4.7 0 0 0 12 4.6zM10.1 18.2a2.0 2.0 0 0 0 3.8 0" }, wide: 537, page: alerts },
        { title: qsTr("Advanced"), glyph: "gears", wide: 537, page: advanced },
    ]

    component Name: Text {
        property real mid
        property real rightEdge: 281
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: rightEdge - 12
        y: mid - height / 2 + 0.5
        horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
        elide: Text.ElideRight
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: Theme.axesFor(13, settings.dark)
        renderType: Text.NativeRendering
    }
    component HelpCircle: PrefHelpButton {
        dark: settings.dark
        face: settings.groundPopup
        helpTitle: qsTr("Calendar Help")
    }

    Component {
        id: general
        Item {
            implicitHeight: 557.5
            Name { text: qsTr("Default calendar app:"); mid: 31.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 19.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                textInset: 31
                items: [{ text: qsTr("Calendar"), value: "calendar" }]
                current: "calendar"
                // Mini Calendar app icon inside the popup.
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 10; y: 4.5; width: 15; height: 15; radius: 3.5
                    color: "#ffffff"
                    border.width: 0.5
                    border.color: settings.dark ? "#555555" : "#d0d0d0"
                    Rectangle {
                        width: parent.width; height: 4.5
                        topLeftRadius: 3.5; topRightRadius: 3.5
                        color: "#ff3b30"
                    }
                    Grid {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 6.5; columns: 4; spacing: 1.5
                        Repeater {
                            model: 8
                            Rectangle { width: 1.5; height: 1.5; radius: 0.75; color: "#8e8e93" }
                        }
                    }
                }
            }

            Name { text: qsTr("Days per week:"); mid: 64.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 52.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [{ text: "5", value: 5 }, { text: "7", value: 7 }]
                current: Prefs.daysPerWeek
                onChosen: (value) => Prefs.daysPerWeek = value
            }

            Name { text: qsTr("Start week on:"); mid: 97.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 85.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [
                    { text: qsTr("System Setting (%1)").arg(Logic.localeWeekday(App.firstWeekday, "long")), value: -1 },
                    {},
                    { text: Logic.localeWeekday(0, "long"), value: 0 },
                    { text: Logic.localeWeekday(1, "long"), value: 1 },
                    { text: Logic.localeWeekday(6, "long"), value: 6 }
                ]
                current: [-1, 0, 1, 6].includes(Prefs.weekStart) ? Prefs.weekStart : -1
                onChosen: (value) => Prefs.weekStart = value
            }
            Column {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 113.5
                spacing: 0
                Text {
                    text: qsTr("Calendar will use the setting from")
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, settings.dark)
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    renderType: Text.NativeRendering
                }
                Row {
                    spacing: 0
                    Text {
                        text: qsTr("Language & Region")
                        color: settings.linkBlue
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.letterSpacing: Theme.trackingFor(11, text)
                        font.variableAxes: Theme.axesFor(11, settings.dark)
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 14
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: App.openSettings("language")
                        }
                    }
                    Text {
                        text: "."
                        color: settings.colors.label.primary
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.letterSpacing: Theme.trackingFor(11, text)
                        font.variableAxes: Theme.axesFor(11, settings.dark)
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 14
                        renderType: Text.NativeRendering
                    }
                }
            }

            Name { text: qsTr("Scroll in week view by:"); mid: 160.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 148.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [
                    { text: qsTr("Day"), value: "day" },
                    { text: qsTr("Week"), value: "week" },
                    { text: qsTr("Week, stop on today"), value: "weekToday" },
                ]
                current: Prefs.scrollBy
                onChosen: (value) => Prefs.scrollBy = value
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 36; y: 192; height: 1; color: settings.ruleColor }

            Name { text: qsTr("Day starts at:"); mid: 225.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 213.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [5, 6, 7, 8, 9, 10, 11, 12].map(hour => ({
                    text: App.hour24 ? String(hour).padStart(2, "0") + ":00" : hour === 12 ? qsTr("Noon") : qsTr("%1:00 AM").arg(hour), value: hour }))
                current: Prefs.dayStart
                onChosen: (value) => Prefs.dayStart = value
            }

            Name { text: qsTr("Day ends at:"); mid: 258.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 246.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23].map(hour => ({
                    text: App.hour24 ? String(hour).padStart(2, "0") + ":00" : hour === 12 ? qsTr("Noon") : qsTr("%1:00 PM").arg(hour - 12), value: hour }))
                current: Prefs.dayEnd
                onChosen: (value) => Prefs.dayEnd = value
            }

            Name { text: qsTr("Show:"); mid: 291.5 }
            PrefPopup {
                id: hoursShownPop
                anchors.left: parent.left; anchors.leftMargin: 289; y: 279.5; width: 63.5
                dark: settings.dark
                color: settings.groundPopup
                items: [6, 8, 10, 12, 14, 16, 18, 24].map(n => ({ text: String(n), value: n }))
                current: Prefs.hoursShown
                onChosen: (value) => Prefs.hoursShown = value
            }
            Text {
                anchors.left: hoursShownPop.right; anchors.leftMargin: 8; y: 291.5 - height / 2 + 0.5
                text: qsTr("hours at a time")
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: Theme.axesFor(13, settings.dark)
                renderType: Text.NativeRendering
            }

            Name { text: qsTr("Default event duration:"); mid: 324.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 312.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [15, 30, 45, 60, 90, 120].map(minutes => ({
                    text: minutes === 60 ? qsTr("1 hour") : minutes === 120 ? qsTr("2 hours") : qsTr("%1 minutes").arg(minutes), value: minutes }))
                current: Prefs.duration
                onChosen: (value) => Prefs.duration = value
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 36; y: 356; height: 1; color: settings.ruleColor }

            Name { text: qsTr("Default Calendar:"); mid: 389.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 289; y: 377.5; width: 198
                dark: settings.dark
                color: settings.groundPopup
                items: [{ text: qsTr("Selected calendar"), value: "" }].concat(Prefs.calendarNames)
                current: Prefs.calendarNames.some(item => item.value === Prefs.defaultCalendar) ? Prefs.defaultCalendar : ""
                onChosen: (value) => Prefs.defaultCalendar = value
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 36; y: 421; height: 1; color: settings.ruleColor }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 438.5
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show Birthdays calendar")
                checked: Prefs.showBirthdays
                onToggled: Prefs.showBirthdays = !Prefs.showBirthdays
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 460.5
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show Holidays calendar")
                checked: Prefs.showHolidays
                onToggled: Prefs.showHolidays = !Prefs.showHolidays
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 36; y: 492; height: 1; color: settings.ruleColor }

            PrefCheck {
                id: altCalChk
                anchors.left: parent.left; anchors.leftMargin: 36; y: 517.5
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show alternate calendar:")
                checked: Prefs.alternateCalendar
                onToggled: Prefs.alternateCalendar = !Prefs.alternateCalendar
            }
            PrefPopup {
                anchors.left: altCalChk.right; anchors.leftMargin: 8; y: 513.5; width: 181
                dark: settings.dark
                enabled: Prefs.alternateCalendar
                color: Prefs.alternateCalendar ? settings.groundPopup : settings.disabledPopup
                items: [
                    { text: qsTr("Chinese"), value: "chinese" },
                    { text: qsTr("Hebrew"), value: "hebrew" },
                    { text: qsTr("Islamic"), value: "islamic" },
                    { text: qsTr("Korean"), value: "korean" },
                ]
                current: Prefs.alternateCalendarKind
                onChosen: (value) => Prefs.alternateCalendarKind = value
            }
            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 513.5
                helpTitle: qsTr("General Calendar Settings")
                helpBody: qsTr("Choose how many days appear in Week view, which day starts your week, your working hours, your default calendar for new events, and whether Birthdays, Holidays, or alternate lunar calendars appear.")
            }
        }
    }

    Component {
        id: accounts
        Item {
            implicitHeight: 280
            Rectangle {
                id: acctListBox
                anchors.left: parent.left; anchors.leftMargin: 20; y: 18
                width: 170; height: 220
                radius: 8
                color: settings.boxFill
                border.width: 0.5
                border.color: settings.ruleColor
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 6; anchors.right: parent.right; anchors.rightMargin: 6; y: 6
                    height: 42
                    radius: 6
                    color: settings.dark ? "#444241" : "#e5e5e5"
                    Column {
                        anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text {
                            text: qsTr("On My Computer")
                            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 600
                            color: settings.colors.label.primary
                            renderType: Text.NativeRendering
                        }
                        Text {
                            text: qsTr("Local Calendars")
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: settings.colors.label.secondary
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
            Rectangle {
                anchors.left: acctListBox.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 20; y: 18
                height: 220
                radius: 10
                color: settings.boxFill
                Name { text: qsTr("Description:"); mid: 34; rightEdge: 106 }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 114; y: 34 - height / 2
                    text: qsTr("On My Computer")
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: settings.colors.label.primary
                    renderType: Text.NativeRendering
                }
                Name { text: qsTr("Refresh Calendars:"); mid: 68; rightEdge: 106 }
                PrefPopup {
                    anchors.left: parent.left; anchors.leftMargin: 114; y: 56; width: 170
                    dark: settings.dark
                    color: settings.cardPopup
                    items: [{ text: qsTr("Automatically"), value: "auto" }, { text: qsTr("Every 15 minutes"), value: "15" }, { text: qsTr("Manually"), value: "manual" }]
                    current: Prefs.refreshInterval
                    onChosen: (value) => Prefs.refreshInterval = value
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 110
                    horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                    wrapMode: Text.WordWrap
                    text: qsTr("Manage iCloud and CalDAV calendar accounts in System Settings ▸ Apple Account.")
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: settings.colors.label.secondary
                    renderType: Text.NativeRendering
                }
            }
            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 244
                helpTitle: qsTr("Calendar Accounts")
                helpBody: qsTr("Local calendars are stored as standard iCalendar (.ics) files in your home folder. You can import or export .ics files and Calendar Archives (.icbu) from the File menu.")
            }
        }
    }

    Component {
        id: alerts
        Item {
            implicitHeight: 398
            Name { text: qsTr("Account:"); mid: 31.5; rightEdge: 201 }
            PrefPopup {
                id: alertsAccountPop
                anchors.left: parent.left; anchors.leftMargin: 209; y: 19.5; width: 181
                dark: settings.dark
                color: settings.groundPopup
                items: [{ text: qsTr("On My Computer"), value: "local" }]
                current: "local"
            }

            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 63.5
                height: 134
                radius: 12
                color: settings.boxFill
                Name { text: qsTr("Events:"); mid: 32; rightEdge: 195.5 }
                PrefPopup {
                    anchors.left: parent.left; anchors.leftMargin: 203.5; y: 20; width: 188.5
                    dark: settings.dark
                    color: settings.cardPopup
                    items: Logic.alertChoices(false, Prefs.alertFor(false)).map(it => it && it.text !== undefined ? ({ text: qsTr(it.text), value: it.value }) : it)
                    current: Prefs.alertFor(false) ?? "none"
                    onChosen: (value) => Prefs.alert = value === "none" ? "" : String(value)
                }
                Name { text: qsTr("All Day Events:"); mid: 66; rightEdge: 195.5 }
                PrefPopup {
                    anchors.left: parent.left; anchors.leftMargin: 203.5; y: 54; width: 188.5
                    dark: settings.dark
                    color: settings.cardPopup
                    items: Logic.alertChoices(true, Prefs.alertFor(true)).map(it => it && it.text !== undefined ? ({ text: qsTr(it.text), value: it.value }) : it)
                    current: Prefs.alertFor(true) ?? "none"
                    onChosen: (value) => Prefs.dayAlert = value === "none" ? "" : String(value)
                }
                PrefCheck {
                    objectName: "calLocalOnlyAlertsCheck"
                    anchors.left: parent.left; anchors.leftMargin: 98; y: 97.5
                    enabled: false // Unavailable: local-only Calendar accounts have no cloud alert sync
                    dark: settings.dark
                    front: settings.looksActive
                    accent: settings.checkAccent
                    checked: false
                    text: qsTr("Use these default alerts on only this computer")
                }
            }

            Name { text: qsTr("Birthdays:"); mid: 229.5; rightEdge: 215.5 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 223.5; y: 217.5; width: 188.5
                dark: settings.dark
                color: settings.groundPopup
                items: Logic.alertChoices(true, Prefs.birthdayAlert === "" ? null : Number(Prefs.birthdayAlert)).map(it => it && it.text !== undefined ? ({ text: qsTr(it.text), value: it.value }) : it)
                current: Prefs.birthdayAlert === "" ? "none" : Number(Prefs.birthdayAlert)
                onChosen: (value) => Prefs.birthdayAlert = value === "none" ? "" : String(value)
            }

            PrefCheck {
                objectName: "calTimeToLeaveCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 253.5
                enabled: false // Unavailable: no location or live traffic-routing backend
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Time to Leave")
                checked: false
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 275
                width: 465
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Not available. Time to Leave requires location services and live traffic routing.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: Theme.axesFor(11, settings.dark)
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                renderType: Text.NativeRendering
            }

            PrefCheck {
                objectName: "calShowSharedMessagesCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 332.5
                enabled: false // Unavailable: no CalDAV shared-calendar server notification backend
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show shared calendar messages in Notification Center")
                checked: false
            }
            PrefCheck {
                objectName: "calShowInvitationMessagesCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 354.5
                enabled: false // Unavailable: no CalDAV/iTIP invitation server notification backend
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show invitation messages in Notification Center")
                checked: false
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 374
                width: 445
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Not available — shared calendar and invitation server notifications are not supported.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.letterSpacing: Theme.trackingFor(10, text)
                font.variableAxes: Theme.axesFor(10, settings.dark)
                renderType: Text.NativeRendering
            }
            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 346.5
                helpTitle: qsTr("Calendar Alerts")
                helpBody: qsTr("Set default reminder times for timed events, all-day events, and birthdays.")
            }
        }
    }

    Component {
        id: advanced
        Item {
            implicitHeight: 346
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 19.5
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Recognize Event Details")
                checked: Prefs.recognizeEventDetails
                onToggled: Prefs.recognizeEventDetails = !Prefs.recognizeEventDetails
            }
            Row {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 38
                spacing: 0
                Text {
                    text: qsTr("Configure search and suggestions in ")
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, settings.dark)
                    renderType: Text.NativeRendering
                }
                Text {
                    text: qsTr("Spotlight Settings")
                    color: settings.linkBlue
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, settings.dark)
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: App.openSettings("spotlight")
                    }
                }
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 20; y: 59; height: 1; color: settings.ruleColor }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 76.5
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Turn on time zone support")
                checked: Prefs.timeZoneSupport
                onToggled: Prefs.timeZoneSupport = !Prefs.timeZoneSupport
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 20; y: 108; height: 1; color: settings.ruleColor }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 125.5
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show events in year view")
                checked: Prefs.yearEvents
                onToggled: Prefs.yearEvents = !Prefs.yearEvents
            }
            PrefCheck {
                objectName: "calWeekNumbersCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 147.5
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show week numbers")
                checked: Prefs.weekNumbers
                onToggled: Prefs.weekNumbers = !Prefs.weekNumbers
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 169.5
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Show invitee declines")
                checked: Prefs.showInviteeDeclines
                onToggled: Prefs.showInviteeDeclines = !Prefs.showInviteeDeclines
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 20; y: 201; height: 1; color: settings.ruleColor }

            PrefCheck {
                objectName: "calSeparateWindowsCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 218.5
                enabled: false // Unavailable: Calendar edits events in the inline inspector popover
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Open events in separate windows")
                checked: false
            }
            PrefCheck {
                objectName: "calAskBeforeSendingCheck"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 240.5
                enabled: false // Unavailable: Calendar does not send iTIP email updates to invitees
                dark: settings.dark
                front: settings.looksActive
                accent: settings.checkAccent
                text: qsTr("Ask before sending changes to events")
                checked: false
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 36; y: 260
                width: 445
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                text: qsTr("Not available — events edit inline and iTIP email updates are not sent.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.letterSpacing: Theme.trackingFor(10, text)
                font.variableAxes: Theme.axesFor(10, settings.dark)
                renderType: Text.NativeRendering
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 20; y: 280; height: 1; color: settings.ruleColor }

            Rectangle {
                id: removeRecentsBtn
                objectName: "calRemoveRecentsBtn"
                anchors.left: parent.left; anchors.leftMargin: 36; y: 301.5
                width: 280.5; height: 24
                radius: 6
                readonly property bool canClear: Prefs.hasRecents
                color: !canClear
                    ? (settings.dark ? "#302e2d" : "#f5f5f5")
                    : (removeRecentsMa.pressed
                        ? (settings.dark ? "#4b4948" : "#e2e2e2")
                        : (removeRecentsMa.containsMouse
                            ? (settings.dark ? "#42403f" : "#ebebeb")
                            : (settings.dark ? "#3a3837" : "#ffffff")))
                border.width: canClear ? 0.5 : 0
                border.color: settings.dark ? "#545251" : "#d0d0d0"
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Remove all recent locations and attendees")
                    color: removeRecentsBtn.canClear
                        ? settings.colors.label.primary
                        : (settings.dark ? "#6d6c6b" : "#b8b8b8")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: removeRecentsMa
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: removeRecentsBtn.canClear
                    cursorShape: removeRecentsBtn.canClear ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        Prefs.clearRecents();
                        settings.showHelp(
                            "Recent Locations and Attendees Removed",
                            "All saved recent event locations and invitees have been cleared from Calendar."
                        );
                    }
                }
            }
            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 301.5
                helpTitle: qsTr("Advanced Calendar Settings")
                helpBody: qsTr("Enable time zone support to view and schedule events in any city’s time zone, show ISO week numbers in Month and Year views, or show events directly in Year view.")
            }
        }
    }
}
