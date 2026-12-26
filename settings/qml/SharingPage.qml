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
        property bool useSystemState: false
        property bool systemChecked: false
        property string addressHint: ""
        signal systemToggled(bool next)
        readonly property bool checked: useSystemState && systemChecked

        width: parent.width
        height: 52
        enabled: row.useSystemState
        opacity: row.useSystemState ? 1.0 : 0.55

        PaneIcon {
            x: 12.5
            anchors.verticalCenter: parent.verticalCenter
            size: Look.largeRowIcon
            glyph: row.glyph
            tint: row.tint
        }
        Label {
            x: 52
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
        }
        Label {
            visible: !row.useSystemState
            anchors.right: parent.right
            anchors.rightMargin: Look.boxPadding
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.color.label.secondary
            text: qsTr("Not available")
        }
        Row {
            visible: row.useSystemState
            x: parent.width - 12 - width
            anchors.verticalCenter: parent.verticalCenter
            spacing: 11.5
            Switch {
                anchors.verticalCenter: parent.verticalCenter
                checked: row.checked
                onToggled: row.systemToggled(!row.checked)
            }
            InfoButton {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: infoSheet.openFor(row.label, row.key, row.checked, row.useSystemState, row.addressHint)
            }
        }
    }

    SectionHeading {
        visible: page.settings.pane === "airdrop"
        first: true
        text: qsTr("AirDrop & Handoff")
    }
    Box {
        visible: page.settings.pane === "airdrop"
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
            enabled: false
            opacity: 0.55
            label: qsTr("Allow Handoff between this computer and your devices")
            value: qsTr("Not available")
        }
    }

    SectionHeading {
        first: page.settings.pane !== "airdrop"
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
        ShareRow {
            key: "sharingRemoteLogin"; label: qsTr("Remote Login"); glyph: "terminal"; tint: "gray"
            useSystemState: Sharing.remoteLoginAvailable
            systemChecked: Sharing.remoteLogin
            onSystemToggled: (next) => {
                if (!next)
                    stopConfirm.open = true;
                else
                    Sharing.setRemoteLogin(true);
            }
            addressHint: "ssh " + Sharing.user + "@" + Sharing.hostname + ".local"
        }
        ShareRow { key: "sharingRemoteScript"; label: qsTr("Remote Application Scripting"); glyph: "scriptScroll"; tint: "gray" }
    }

    Box {
        Item {
            width: parent.width
            height: 36
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Local hostname")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: Sharing.hostname + ".local"
            }
        }
        Item {
            width: parent.width
            height: 48
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: editHostBtn.x - x - 52
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("Computers on your local network can access your computer at this address.")
            }
            PushButton {
                id: editHostBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Edit…")
                onClicked: {
                    name.value = Sharing.hostname;
                    name.text = Sharing.hostname;
                    hostSheet.open = true;
                }
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 33.5
        HelpButton {
            anchors.right: parent.right
            y: 9.5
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
                    enabled: infoSheet.useSystem
                    checked: infoSheet.useSystem && (
                        infoSheet.prefKey === "sharingPrinter" ? Sharing.printerSharing
                        : infoSheet.prefKey === "sharingRemoteLogin" ? Sharing.remoteLogin
                        : Sharing.screenSharing)
                    onToggled: {
                        if (infoSheet.prefKey === "sharingPrinter") Sharing.setPrinterSharing(!Sharing.printerSharing);
                        else if (infoSheet.prefKey === "sharingRemoteLogin") {
                            if (Sharing.remoteLogin) {
                                infoSheet.close();
                                stopConfirm.open = true;
                            } else {
                                Sharing.setRemoteLogin(true);
                            }
                        } else Sharing.setScreenSharing(!Sharing.screenSharing);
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
