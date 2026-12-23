import QtQuick
import Ambrosia
import Settings

// General › Sharing, as macOS 26 System Settings lays it out: Content & Media
// (File, Media, Screen Sharing, Content Caching), Accessories & Internet
// (Bluetooth, Printer, Internet Sharing), and Advanced (Remote Management,
// Remote Login, Local hostname).
Page {
    id: page

    Component.onCompleted: Sharing.read()

    component ShareRow: Item {
        id: row
        property string key
        property string label
        property string glyph
        property string tint: "gray"
        property bool defaultOn: false
        property bool useSystemState: false
        property bool systemChecked: false
        property string addressHint: ""
        signal systemToggled(bool next)
        readonly property bool checked: useSystemState ? systemChecked : (Preferences.all[key] ?? defaultOn)

        width: parent.width
        height: 52

        PaneIcon {
            x: Look.boxPadding
            anchors.verticalCenter: parent.verticalCenter
            size: 28
            glyph: row.glyph
            tint: row.tint
        }
        Label {
            x: 48
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
        }
        Row {
            x: parent.width - Look.boxPadding - width
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Switch {
                anchors.verticalCenter: parent.verticalCenter
                checked: row.checked
                onToggled: {
                    if (row.useSystemState) row.systemToggled(!row.checked);
                    else Preferences.set(row.key, !row.checked);
                }
            }
            InfoButton {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: infoSheet.openFor(row.label, row.key, row.checked, row.useSystemState, row.addressHint)
            }
        }
    }

    SectionHeading {
        first: true
        text: qsTr("AirDrop & Handoff")
    }
    Box {
        FormRow {
            icon: "airdrop"
            iconTint: "blue"
            label: qsTr("AirDrop")
            PopUpButton {
                items: [
                    { text: qsTr("No One"), value: "off" },
                    { text: qsTr("Contacts Only"), value: "contacts" },
                    { text: qsTr("Everyone"), value: "everyone" },
                ]
                current: Preferences.all.airdrop ?? "contacts"
                onChosen: (v) => Preferences.set("airdrop", v)
            }
        }
        FormRow {
            label: qsTr("Allow Handoff between this computer and your devices")
            Switch {
                checked: Preferences.all.handoffEnabled ?? true
                onToggled: Preferences.set("handoffEnabled", !checked)
            }
        }
    }

    SectionHeading {
        text: qsTr("Content & Media")
    }
    Box {
        ShareRow { key: "sharingFile"; label: qsTr("File Sharing"); glyph: "folder"; tint: "cyan"; addressHint: "smb://" + Sharing.hostname + ".local" }
        ShareRow { key: "sharingMedia"; label: qsTr("Media Sharing"); glyph: "musicNote"; tint: "orange" }
        ShareRow {
            key: "sharingScreen"; label: qsTr("Screen Sharing"); glyph: "screenSharing"; tint: "indigo"
            useSystemState: Sharing.screenSharingAvailable
            systemChecked: Sharing.screenSharing
            onSystemToggled: (next) => Sharing.setScreenSharing(next)
            addressHint: "rdp://" + Sharing.hostname + ".local"
        }
        ShareRow { key: "sharingCaching"; label: qsTr("Content Caching"); glyph: "caching"; tint: "gray" }
    }

    SectionHeading { text: qsTr("Accessories & Internet") }
    Box {
        ShareRow { key: "sharingBluetooth"; label: qsTr("Bluetooth Sharing"); glyph: "bluetooth"; tint: "blue" }
        ShareRow {
            key: "sharingPrinter"; label: qsTr("Printer Sharing"); glyph: "printer"; tint: "gray"
            useSystemState: Sharing.printerSharingAvailable
            systemChecked: Sharing.printerSharing
            onSystemToggled: (next) => Sharing.setPrinterSharing(next)
            addressHint: "ipp://" + Sharing.hostname + ".local:631"
        }
        ShareRow { key: "sharingInternet"; label: qsTr("Internet Sharing"); glyph: "network"; tint: "blue" }
    }

    SectionHeading { text: qsTr("Advanced") }
    Box {
        ShareRow { key: "sharingRemoteMgmt"; label: qsTr("Remote Management"); glyph: "binoculars"; tint: "gray" }
        FormRow {
            visible: Sharing.remoteLoginAvailable
            height: 52
            icon: "computer"
            iconTint: "gray"
            label: qsTr("Remote Login")
            description: qsTr("Log in to this computer from another: ssh %1@%2.local").arg(Sharing.user).arg(Sharing.hostname)
            Switch {
                checked: Sharing.remoteLogin
                onToggled: {
                    if (checked)
                        stopConfirm.open = true;
                    else
                        Sharing.setRemoteLogin(true);
                }
            }
        }
    }

    Box {
        FormRow {
            label: qsTr("Local hostname")
            description: qsTr("Computers on your local network can access your computer at this address.")
            Row {
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Sharing.hostname + ".local"
                }
                PushButton {
                    text: qsTr("Edit…")
                    onClicked: {
                        name.value = Sharing.hostname;
                        name.text = Sharing.hostname;
                        hostSheet.open = true;
                    }
                }
            }
        }
    }

    Sheet {
        id: infoSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        property string titleText: ""
        property string prefKey: ""
        property bool prefOn: false
        property bool useSystem: false
        property string addressHint: ""
        function openFor(t, k, on, sys, addr) {
            titleText = t;
            prefKey = k;
            prefOn = on;
            useSystem = !!sys;
            addressHint = addr || "";
            open = true;
        }
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: infoSheet.titleText
                Switch {
                    checked: infoSheet.useSystem
                        ? (infoSheet.prefKey === "sharingPrinter" ? Sharing.printerSharing : Sharing.screenSharing)
                        : (Preferences.all[infoSheet.prefKey] ?? false)
                    onToggled: {
                        if (infoSheet.useSystem) {
                            if (infoSheet.prefKey === "sharingPrinter") Sharing.setPrinterSharing(!Sharing.printerSharing);
                            else Sharing.setScreenSharing(!Sharing.screenSharing);
                        } else {
                            Preferences.set(infoSheet.prefKey, !(Preferences.all[infoSheet.prefKey] ?? false));
                        }
                    }
                }
            }
            FormRow {
                visible: infoSheet.addressHint !== ""
                label: qsTr("Address")
                Row {
                    spacing: 8
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.color.label.secondary
                        text: infoSheet.addressHint
                    }
                    PushButton {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Copy")
                        onClicked: Sharing.copyAddress(infoSheet.addressHint)
                    }
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: infoSheet.close()
            }
        ]
    }

    Sheet {
        id: stopConfirm
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            close();
            Sharing.setRemoteLogin(false);
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            font.weight: 600
            text: qsTr("Turn off Remote Login?")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.color.label.secondary
            text: qsTr("Anyone connected over SSH, and anyone relying on it to reach this computer, will be cut off.")
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 88
                onClicked: stopConfirm.close()
            },
            PushButton {
                text: qsTr("Turn Off")
                primary: true
                minimumWidth: 88
                onClicked: stopConfirm.accepted()
            }
        ]
    }

    Sheet {
        id: hostSheet
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            Sharing.setHostname(name.text);
            close();
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Local hostname")
                NameField {
                    id: name
                    width: 180
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 80
                onClicked: hostSheet.close()
            },
            PushButton {
                text: qsTr("OK")
                primary: true
                minimumWidth: 80
                onClicked: hostSheet.accepted()
            }
        ]
    }
}
