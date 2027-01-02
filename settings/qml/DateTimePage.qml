import QtQuick
import Ambrosia
import Settings

// General › Date & Time, as macOS 26 System Settings lays it out: automatic
// date/time & NTP source with Set… sheet, Date and time + 24-hour time,
// automatic time zone toggle, Time zone + Time zone city, and Help button.
Page {
    id: page

    property var now: new Date()
    readonly property bool autoZone: Preferences.all.autoTimeZone ?? true

    Timer {
        interval: 1000
        repeat: true
        running: page.visible
        onTriggered: page.now = new Date()
    }
    onVisibleChanged: if (visible) page.now = new Date()
    Component.onCompleted: DateTime.read()

    Box {
        FormRow {
            height: 36.5
            label: qsTr("Set time and date automatically")
            Switch {
                checked: DateTime.automatic
                onToggled: DateTime.setAutomatic(!checked)
            }
        }
        FormRow {
            objectName: "dateTimeSourceRow"
            visible: DateTime.automatic && DateTime.source !== ""
            height: 40
            contentOffset: -1.5
            label: qsTr("Source")
            Row {
                spacing: 9
                Label {
                    objectName: "dateTimeSourceLabel"
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: DateTime.source
                }
                PushButton {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -0.5
                    text: qsTr("Set…")
                    onClicked: {
                        sourceField.value = DateTime.source;
                        sourceSheet.open = true;
                    }
                }
            }
        }
    }

    Box {
        FormRow {
            height: 36
            contentOffset: 0.5
            label: qsTr("Date and time")
            Row {
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    font.features: ({ "tnum": 1 })
                    text: {
                        const loc = Qt.locale();
                        const name = String(loc.name || "");
                        const h24 = Preferences.all.clock24 ?? false;
                        if (/^ko(?:$|[_-])/i.test(name))
                            return loc.toString(page.now, h24 ? "yyyy년 M월 d일 HH:mm:ss" : "yyyy년 M월 d일 AP h:mm:ss");
                        if (/^ar(?:$|[_-])/i.test(name))
                            return loc.toString(page.now, h24 ? "d MMM yyyy، HH:mm:ss" : "d MMM yyyy، h:mm:ss\u202FAP");
                        return loc.toString(page.now, h24 ? "MMM d, yyyy 'at' HH:mm:ss" : "MMM d, yyyy 'at' h:mm:ss\u202FAP");
                    }
                }
                PushButton {
                    objectName: "dateTimeSetManualBtn"
                    visible: !DateTime.automatic
                    text: qsTr("Set…")
                    onClicked: {
                        manualDateTimePane.setFromDate(new Date());
                        manualDateTimePane.automatic = DateTime.automatic;
                        manualDateTimePane.timeServer = DateTime.source;
                        manualDateTimePane.snapshotOriginals();
                        clockSheet.open = true;
                    }
                }
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("24-hour time")
            Switch {
                checked: Preferences.all.clock24 ?? false
                onToggled: Preferences.set("clock24", !checked)
            }
        }
    }

    Box {
        FormRow {
            height: 36.5
            label: qsTr("Set time zone automatically using your current location")
            Switch {
                checked: page.autoZone
                onToggled: {
                    const next = !page.autoZone;
                    Preferences.set("autoTimeZone", next);
                    if (next)
                        DateTime.detectZone();
                }
            }
        }
        FormRow {
            height: 36
            contentOffset: 0.5
            label: qsTr("Time zone")
            Row {
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: DateTime.zoneName
                }
                PushButton {
                    visible: !page.autoZone
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Set…")
                    onClicked: zones.open = true
                }
            }
        }
        FormRow {
            height: 36
            contentOffset: 0.5
            label: qsTr("Time zone city")
            value: DateTime.city
        }
    }

    Item {
        width: Look.boxWidth
        height: 36
        HelpButton {
            anchors.right: parent.right
            y: 10
        }
    }

    ChooserSheet {
        id: zones
        settings: page.settings
        title: qsTr("Select a time zone")
        items: DateTime.zones
        onPicked: (value) => DateTime.setZone(value)
    }

    Sheet {
        id: sourceSheet
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            const srv = sourceField.text.trim();
            DateTime.setSource(srv);
            close();
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Source")
                NameField {
                    id: sourceField
                    width: 220
                    placeholder: "0.arch.pool.ntp.org"
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 80
                onClicked: sourceSheet.close()
            },
            PushButton {
                text: qsTr("Set")
                primary: true
                minimumWidth: 80
                onClicked: sourceSheet.accepted()
            }
        ]
    }

    Sheet {
        id: clockSheet
        objectName: "dateTimeManualSheetHost"
        settings: page.settings
        sheetWidth: 622
        chromeless: true
        onAccepted: {
            if (!manualDateTimePane.canSave)
                return;
            if (manualDateTimePane.automatic !== DateTime.automatic)
                DateTime.setAutomatic(manualDateTimePane.automatic);
            if (!manualDateTimePane.automatic) {
                if (!DateTime.setTime(manualDateTimePane.formattedIso()))
                    return;
            }
            close();
        }
        DateTimeManualPrefsPane {
            id: manualDateTimePane
            objectName: "dateTimeManualPane"
            hostedInSheet: true
            dark: Look.dark
            onRevertClicked: manualDateTimePane.revertToOriginals()
            onSaveClicked: clockSheet.accepted()
            onOpenLanguageRegionClicked: {
                clockSheet.close();
                if (page.settings && page.settings.choose)
                    page.settings.choose("language");
            }
        }
    }
}
