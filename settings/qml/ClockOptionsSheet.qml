import QtQuick
import Ambrosia
import Settings

// Menu Bar's Clock Options…: how the clock reads. Our own layout after the
// Mac's, which wasn't photographed.
Sheet {
    id: sheet

    sheetWidth: 470
    below: 24
    onAccepted: close()

    SectionHeading {
        first: true
        width: parent.width
        text: qsTr("Date")
    }
    Box {
        width: parent.width
        FormRow {
            label: qsTr("Show date")
            Switch {
                checked: Preferences.all.clockDate ?? true
                onToggled: Preferences.set("clockDate", !checked)
            }
        }
        FormRow {
            label: qsTr("Show the day of the week")
            Switch {
                checked: Preferences.all.clockWeekday ?? true
                onToggled: Preferences.set("clockWeekday", !checked)
            }
        }
    }
    SectionHeading {
        width: parent.width
        text: qsTr("Time")
    }
    Box {
        width: parent.width
        FormRow {
            label: qsTr("Style")
            PopUpButton {
                items: [
                    { text: qsTr("Digital"), value: "digital" },
                    { text: qsTr("Analog"), value: "analog" },
                ]
                current: (Preferences.all.clockAnalog ?? false) ? "analog" : "digital"
                onChosen: (v) => Preferences.set("clockAnalog", v === "analog")
            }
        }
        FormRow {
            label: qsTr("Use a 24-hour clock")
            enabled: !(Preferences.all.clockAnalog ?? false)
            opacity: enabled ? 1 : 0.45
            Switch {
                checked: Preferences.all.clock24 ?? false
                onToggled: Preferences.set("clock24", !checked)
            }
        }
        FormRow {
            label: qsTr("Show AM/PM")
            enabled: !(Preferences.all.clockAnalog ?? false) && !(Preferences.all.clock24 ?? false)
            opacity: enabled ? 1 : 0.45
            Switch {
                checked: Preferences.all.clockAmPm ?? true
                onToggled: Preferences.set("clockAmPm", !checked)
            }
        }
        FormRow {
            label: qsTr("Flash the time separators")
            enabled: !(Preferences.all.clockAnalog ?? false)
            opacity: enabled ? 1 : 0.45
            Switch {
                checked: Preferences.all.clockFlash ?? false
                onToggled: Preferences.set("clockFlash", !checked)
            }
        }
        FormRow {
            label: qsTr("Display the time with seconds")
            enabled: !(Preferences.all.clockAnalog ?? false)
            opacity: enabled ? 1 : 0.45
            Switch {
                checked: Preferences.all.clockSeconds ?? false
                onToggled: Preferences.set("clockSeconds", !checked)
            }
        }
    }

    trailing: PushButton {
        text: qsTr("Done")
        primary: true
        onClicked: sheet.close()
    }
}
