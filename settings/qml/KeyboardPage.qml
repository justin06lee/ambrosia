import QtQuick
import Ambrosia
import Settings

// Keyboard: repeat rate & delay, globe key, keyboard navigation, shortcuts,
// Text Input (Input Sources & Text Replacements), and Dictation, as macOS 26
// System Settings lays it out.
Page {
    id: page

    Component.onCompleted: Keyboard.read()

    Box {
        Item {
            width: parent.width
            height: 75
            Column {
                x: Look.boxPadding
                y: Look.boxPadding
                spacing: 8
                Label { text: qsTr("Key repeat rate") }
                Slider {
                    trackWidth: 221
                    ticks: 8
                    snaps: true
                    captions: [qsTr("Off"), qsTr("Fast")]
                    value: Keyboard.repeatStep / 7
                    onMoved: (value) => Keyboard.repeatStep = Math.round(value * 7)
                    Label {
                        x: 31
                        y: parent.height - height
                        text: qsTr("Slow")
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
            }
            Column {
                x: 244
                y: Look.boxPadding
                spacing: 8
                Label { text: qsTr("Delay until repeat") }
                Slider {
                    trackWidth: 221
                    ticks: 6
                    snaps: true
                    captions: [qsTr("Long"), qsTr("Short")]
                    value: Keyboard.delayStep / 5
                    onMoved: (value) => Keyboard.delayStep = Math.round(value * 5)
                }
            }
        }
    }
    Box {
        FormRow {
            visible: Keyboard.backlight
            label: qsTr("Keyboard brightness")
            Slider {
                trackWidth: 188
                minGlyph: "sunLow"
                maxGlyph: "sunHigh"
                value: Keyboard.brightness
                onMoved: (value) => Keyboard.brightness = value
            }
        }
        Item {
            width: parent.width
            height: 37.5
            Row {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Label { text: qsTr("Press") }
                Glyph {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "language"
                    size: 13
                    color: Theme.color.label.primary
                }
                Label { text: qsTr("key to") }
            }
            PopUpButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Do Nothing"), value: "none" },
                    { text: qsTr("Change Input Source"), value: "input" },
                    { text: qsTr("Show Emoji & Symbols"), value: "emoji" },
                    { text: qsTr("Start Dictation"), value: "dictation" },
                ]
                current: Preferences.all.globeKeyAction ?? "none"
                onChosen: (v) => Preferences.set("globeKeyAction", v)
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: navSwitch.x - x - 16
                spacing: 2
                Label { text: qsTr("Keyboard navigation") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Use keyboard navigation to move focus between controls. Press the Tab key to move focus forward and Shift Tab to move focus backward.")
                }
            }
            Switch {
                id: navSwitch
                x: parent.width - Look.boxPadding - width
                y: 12
                checked: Preferences.all.keyboardNavigation ?? false
                onToggled: Preferences.set("keyboardNavigation", !checked)
            }
        }
        Item {
            visible: App.hasModule("kcm_keys")
            width: parent.width
            height: 44
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Keyboard Shortcuts…")
                onClicked: App.openModule("kcm_keys")
            }
        }
    }

    SectionHeading {
        text: qsTr("Text Input")
    }
    Box {
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Input Sources")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Keyboard.inputSources
                }
                PushButton {
                    visible: App.hasModule("kcm_keyboard")
                    text: qsTr("Edit…")
                    onClicked: App.openModule("kcm_keyboard")
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Text Replacements…")
                onClicked: replacementsSheet.open = true
            }
        }
    }

    SectionHeading {
        text: qsTr("Dictation")
    }
    Box {
        Item {
            width: parent.width
            height: 47
            Glyph {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                name: "microphone"
                size: 16
                color: Theme.color.label.secondary
            }
            Label {
                x: Look.boxPadding + 22
                anchors.verticalCenter: parent.verticalCenter
                width: dictSwitch.x - x - 14
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("Use Dictation wherever you can type text. To start dictation, use the shortcut or select Start Dictation from the Edit menu.")
            }
            Switch {
                id: dictSwitch
                x: parent.width - Look.boxPadding - width
                y: 10
                checked: Preferences.all.dictationEnabled ?? false
                onToggled: Preferences.set("dictationEnabled", !checked)
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Languages")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Preferences.all.dictationLanguage ?? qsTr("English (United States)")
                }
                PushButton {
                    text: qsTr("Edit…")
                    onClicked: dictLangSheet.open = true
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Microphone source")
            }
            PopUpButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                items: [{ text: qsTr("Automatic"), value: "auto" }]
                current: "auto"
            }
        }
    }

    Sheet {
        id: replacementsSheet
        settings: page.settings
        sheetWidth: 400
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Text Replacements")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("Automatically replace short phrases with longer text as you type.")
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: replacementsSheet.accepted()
            }
        ]
    }

    Sheet {
        id: dictLangSheet
        settings: page.settings
        sheetWidth: 360
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Dictation Language")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Language")
                PopUpButton {
                    items: [
                        { text: qsTr("English (United States)"), value: "English (United States)" },
                        { text: qsTr("English (United Kingdom)"), value: "English (United Kingdom)" },
                        { text: qsTr("Korean"), value: "Korean" },
                        { text: qsTr("Japanese"), value: "Japanese" },
                    ]
                    current: Preferences.all.dictationLanguage ?? "English (United States)"
                    onChosen: (v) => Preferences.set("dictationLanguage", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: dictLangSheet.accepted()
            }
        ]
    }
}
