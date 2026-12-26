import QtQuick
import QtQuick.Shapes
import Ambrosia
import Settings

// Lock Screen, as macOS 26 System Settings lays it out: idle display-off &
// password requirement, lock-screen user/hints/message/Live Activities toggles,
// When Switching User (login window style + power buttons), Accessibility
// Options…, and Help button.
Page {
    id: page

    Component.onCompleted: Power.read()

    readonly property bool showUser: Preferences.all.lockShowUser ?? true
    readonly property bool showHints: Preferences.all.lockShowHints ?? false
    readonly property string passwordHint: Preferences.all.lockPasswordHint ?? ""
    readonly property bool showMessage: Preferences.all.lockShowMessage ?? false
    readonly property string lockMessage: Preferences.all.lockMessage ?? ""
    readonly property bool showLiveActivities: Preferences.all.lockShowLiveActivities ?? true
    readonly property string loginWindowMode: Preferences.all.lockLoginWindowMode ?? "list"
    readonly property bool showPowerButtons: Preferences.all.lockShowPowerButtons ?? true

    // Idle times, as the Mac offers them; one set some other way is offered too.
    function offItems(current) {
        const items = [
            { text: qsTr("For 1 minute"), value: 60 },
            { text: qsTr("For 2 minutes"), value: 120 },
            { text: qsTr("For 3 minutes"), value: 180 },
            { text: qsTr("For 5 minutes"), value: 300 },
            { text: qsTr("For 10 minutes"), value: 600 },
            { text: qsTr("For 20 minutes"), value: 1200 },
            { text: qsTr("For 30 minutes"), value: 1800 },
            { text: qsTr("For 1 hour"), value: 3600 },
            { text: qsTr("For 1 hour, 30 minutes"), value: 5400 },
            { text: qsTr("For 2 hours"), value: 7200 },
            { text: qsTr("For 2 hours, 30 minutes"), value: 9000 },
            { text: qsTr("For 3 hours"), value: 10800 },
            { text: qsTr("Never"), value: 0 },
        ];
        if (!items.some(item => item.value === current))
            items.splice(items.findIndex(item => item.value === 0 || item.value > current), 0,
                         { text: current % 60 === 0 ? qsTr("For %n minute(s)", "", current / 60) : qsTr("For %n second(s)", "", current), value: current });
        return items;
    }
    readonly property var waitItems: [
        { text: qsTr("Immediately"), value: 0 },
        { text: qsTr("After 5 seconds"), value: 5 },
        { text: qsTr("After 1 minute"), value: 60 },
        { text: qsTr("After 5 minutes"), value: 300 },
        { text: qsTr("After 15 minutes"), value: 900 },
        { text: qsTr("After 1 hour"), value: 3600 },
        { text: qsTr("After 4 hours"), value: 14400 },
        { text: qsTr("After 8 hours"), value: 28800 },
        { text: qsTr("Never"), value: -1 },
    ]
    readonly property string warning: "     " + qsTr("Never letting your display turn off may shorten its lifespan and increase energy usage.")

    Box {
        FormRow {
            visible: Power.hasBattery
            firstLine: Look.popupHeight
            label: qsTr("Turn display off on battery when inactive")
            description: Power.displayOffBattery === 0 ? page.warning : ""
            PopUpButton {
                items: page.offItems(Power.displayOffBattery)
                current: Power.displayOffBattery
                onChosen: (value) => Power.setDisplayOff("Battery", value)
            }
        }
        FormRow {
            id: adapterRow
            height: Power.displayOffAdapter === 0 ? 66.5 : Look.controlRow
            firstLine: Look.popupHeight
            label: Power.hasBattery ? qsTr("Turn display off on power adapter when inactive") : qsTr("Turn display off when inactive")
            description: Power.displayOffAdapter === 0 ? page.warning : ""
            Shape {
                parent: adapterRow
                visible: Power.displayOffAdapter === 0
                x: Look.boxPadding
                y: Look.boxPadding + 19.5
                width: 11.5
                height: 10.5
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: Look.dark ? "#ffd60a" : "#f5c200"
                    PathSvg { path: "M6.0 0.5 L11.7 10.4 Q12 11 11.3 11 L0.7 11 Q0 11 0.3 10.4 Z" }
                }
                ShapePath {
                    strokeWidth: -1
                    fillColor: "#1d1d1d"
                    PathSvg { path: "M5.35 3.9 h1.3 v3.4 h-1.3 Z M5.35 8.2 h1.3 v1.3 h-1.3 Z" }
                }
            }
            PopUpButton {
                items: page.offItems(Power.displayOffAdapter)
                current: Power.displayOffAdapter
                onChosen: (value) => Power.setDisplayOff("AC", value)
            }
        }
        Item {
            width: parent.width
            height: 52
            Label {
                x: Look.boxPadding
                y: 10.5
                width: waitPopup.x - x - 16
                text: qsTr("Require password after screen saver begins or display is turned off")
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 16
            }
            PopUpButton {
                id: waitPopup
                x: parent.width - Look.boxPadding - width
                y: 7
                items: page.waitItems
                current: page.waitItems.some(item => item.value === Power.requirePasswordAfter)
                    ? Power.requirePasswordAfter
                    : page.waitItems.reduce((best, item) => item.value >= 0 && Math.abs(item.value - Power.requirePasswordAfter) < Math.abs(best - Power.requirePasswordAfter) ? item.value : best, 0)
                onChosen: (value) => Power.requirePasswordAfter = value
            }
        }
    }

    Box {
        FormRow {
            height: 36.5
            label: qsTr("Show user name and photo")
            Switch {
                checked: page.showUser
                onToggled: Preferences.set("lockShowUser", !page.showUser)
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Show password hints")
            Row {
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: page.showHints
                    onToggled: Preferences.set("lockShowHints", !page.showHints)
                }
                PushButton {
                    anchors.verticalCenter: parent.verticalCenter
                    minimumWidth: 55
                    text: qsTr("Set…")
                    visible: page.showHints
                    onClicked: {
                        hintSheet.draft = page.passwordHint;
                        hintSheet.open = true;
                    }
                }
            }
        }
        FormRow {
            height: 40
            contentOffset: -1.5
            label: qsTr("Show message when locked")
            Row {
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: page.showMessage
                    onToggled: Preferences.set("lockShowMessage", !page.showMessage)
                }
                PushButton {
                    anchors.verticalCenter: parent.verticalCenter
                    minimumWidth: 55
                    text: qsTr("Set…")
                    enabled: page.showMessage
                    onClicked: {
                        messageSheet.draft = page.lockMessage;
                        messageSheet.open = true;
                    }
                }
            }
        }
    }

    Box {
        FormRow {
            height: 36.5
            label: qsTr("Show Live Activities when locked")
            Switch {
                checked: page.showLiveActivities
                onToggled: Preferences.set("lockShowLiveActivities", !page.showLiveActivities)
            }
        }
    }

    SectionHeading { text: qsTr("When Switching User") }
    Box {
        FormRow {
            height: 36.5
            label: qsTr("Login window shows")
            Row {
                spacing: 14.5
                RadioRow {
                    text: qsTr("List of users")
                    checked: page.loginWindowMode !== "name"
                    onClicked: Preferences.set("lockLoginWindowMode", "list")
                }
                RadioRow {
                    text: qsTr("Name and password")
                    checked: page.loginWindowMode === "name"
                    onClicked: Preferences.set("lockLoginWindowMode", "name")
                }
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Show the Sleep, Restart, and Shut Down buttons")
            Switch {
                checked: page.showPowerButtons
                onToggled: Preferences.set("lockShowPowerButtons", !page.showPowerButtons)
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 44
        Row {
            anchors.right: parent.right
            y: 10.5
            spacing: 10
            PushButton {
                text: qsTr("Accessibility Options…")
                onWindow: true
                onClicked: if (page.settings && page.settings.choose) page.settings.choose("accessibility")
            }
            HelpButton {}
        }
    }

    Sheet {
        id: messageSheet
        settings: page.settings
        sheetWidth: 420
        property string draft: ""
        onAccepted: {
            Preferences.set("lockMessage", messageSheet.draft);
            messageSheet.close();
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Lock message")
                NameField {
                    width: 240
                    value: messageSheet.draft
                    placeholder: qsTr("Enter lock screen message")
                    onTextChanged: messageSheet.draft = text
                    onCommitted: (text) => messageSheet.draft = text
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: messageSheet.close()
            },
            PushButton {
                text: qsTr("OK")
                primary: true
                onClicked: messageSheet.accepted()
            }
        ]
    }

    Sheet {
        id: hintSheet
        settings: page.settings
        sheetWidth: 420
        property string draft: ""
        onAccepted: {
            Preferences.set("lockPasswordHint", hintSheet.draft.trim());
            hintSheet.close();
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Password hint")
                NameField {
                    width: 240
                    value: hintSheet.draft
                    placeholder: qsTr("Enter password hint")
                    onTextChanged: hintSheet.draft = text
                    onCommitted: (text) => hintSheet.draft = text
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: hintSheet.close()
            },
            PushButton {
                text: qsTr("OK")
                primary: true
                onClicked: hintSheet.accepted()
            }
        ]
    }
}
