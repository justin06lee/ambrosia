import QtQuick
import Ambrosia
import Settings

// General › Software Update, on PackageKit: available updates, Update Now /
// Check Now, Installed version, Automatic Updates & Beta Updates preferences,
// license footer, and Help button, as macOS 26 System Settings lays it out.
Page {
    id: page

    readonly property int count: Updates.packages.length
    readonly property bool busy: ["reading", "checking", "installing"].includes(Updates.state)
    Component.onCompleted: Updates.read()
    onBusyChanged: {
        if (!busy)
            About.readVersion();
    }

    Box {
        Item {
            width: parent.width
            height: page.busy ? 36 : 52
            PaneIcon {
                visible: !page.busy
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                size: 28
                glyph: (page.count === 0 && Updates.state !== "failed") ? "check" : "update"
                tint: (page.count === 0 && Updates.state !== "failed") ? "green" : "gray"
            }
            Column {
                x: page.busy ? Look.boxPadding : Look.boxPadding + 28 + 10
                anchors.verticalCenter: parent.verticalCenter
                width: actionRow.x - x - 12
                spacing: 1
                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    font.weight: page.count > 0 && !page.busy ? 600 : 400
                    text: Updates.state === "reading" || Updates.state === "idle" ? qsTr("Reading the package lists…")
                        : Updates.state === "checking" ? qsTr("Checking for updates…")
                        : Updates.state === "installing" ? qsTr("Installing updates… %1%").arg(Updates.percent)
                        : Updates.state === "failed" ? qsTr("Couldn't check for updates.")
                        : page.count === 1 ? qsTr("1 update available")
                        : page.count > 1 ? qsTr("%1 updates available").arg(page.count)
                        : qsTr("%1 is up to date.").arg(About.systemName)
                }
                Label {
                    visible: text !== ""
                    width: parent.width
                    elide: Text.ElideRight
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: Updates.state === "failed" ? Updates.error
                        : page.count > 0 ? qsTr("%1 packages ready to install").arg(page.count)
                        : (!page.busy && About.systemVersion) ? (About.systemName + " " + About.systemVersion) : ""
                }
            }
            Row {
                id: actionRow
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Spinner {
                    running: page.busy
                    anchors.verticalCenter: parent.verticalCenter
                }
                PushButton {
                    visible: !page.busy
                    text: qsTr("Check for Updates")
                    onClicked: Updates.check()
                }
                PushButton {
                    visible: page.count > 0 && !page.busy
                    text: qsTr("Update Now")
                    onClicked: confirm.open = true
                }
                InfoButton {
                    visible: page.count > 0 && !page.busy
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: packagesSheet.open = true
                }
            }
        }
        Item {
            visible: page.count > 0
            width: parent.width
            height: 76
            Label {
                x: Look.boxPadding
                y: 10
                width: parent.width - 2 * Look.boxPadding
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("This update provides improvements, bug fixes, and security updates for %1. Click the info button to review all %2 waiting packages before installing.").arg(About.systemName).arg(page.count)
            }
        }
    }

    Box {
        visible: page.busy
        FormRow {
            height: 36
            label: qsTr("Installed")
            value: About.systemVersion ? About.systemName + " " + About.systemVersion : About.systemName
        }
    }

    Box {
        Item {
            width: parent.width
            height: 37.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                text: qsTr("Automatic Updates")
            }
            Label {
                anchors.right: autoInfo.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                color: Theme.color.label.secondary
                text: Preferences.all.autoUpdates ?? qsTr("Security updates")
            }
            InfoButton {
                id: autoInfo
                x: parent.width - Look.boxPadding - width - 2
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                onClicked: autoSheet.open = true
            }
        }
        Item {
            width: parent.width
            height: 37.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                text: qsTr("Beta Updates")
            }
            Label {
                anchors.right: betaInfo.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                color: Theme.color.label.secondary
                text: Preferences.all.betaUpdates ?? qsTr("Off")
            }
            InfoButton {
                id: betaInfo
                x: parent.width - Look.boxPadding - width - 2
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                onClicked: betaSheet.open = true
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: licenseLabel.height + 17
        Label {
            id: licenseLabel
            anchors.horizontalCenter: parent.horizontalCenter
            y: 9.5
            width: Theme.dark ? 356 : 340
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            textFormat: Text.RichText
            text: qsTr("Use of this software is subject to the <u>original license agreement</u> that accompanied the software being updated.")
        }
    }

    Item {
        width: Look.boxWidth
        height: page.busy ? Look.help + 23 : Look.help + 22.5
        HelpButton {
            anchors.right: parent.right
            anchors.rightMargin: -4
            anchors.bottom: parent.bottom
        }
    }

    Sheet {
        id: packagesSheet
        settings: page.settings
        sheetWidth: 420
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Available Packages (%1)").arg(page.count)
        }
        Box {
            width: parent.width
            Repeater {
                model: Updates.packages.slice(0, 12)
                FormRow {
                    required property var modelData
                    height: 28
                    label: modelData.name
                    value: modelData.version
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: packagesSheet.accepted()
            }
        ]
    }

    Sheet {
        id: autoSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Automatic Updates")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Check for updates")
                PopUpButton {
                    items: [
                        { text: qsTr("Security updates"), value: "Security updates" },
                        { text: qsTr("On"), value: "On" },
                        { text: qsTr("Off"), value: "Off" },
                    ]
                    current: Preferences.all.autoUpdates ?? "Security updates"
                    onChosen: (v) => Preferences.set("autoUpdates", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: autoSheet.accepted()
            }
        ]
    }

    Sheet {
        id: betaSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Beta Updates")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Beta channel")
                PopUpButton {
                    items: [
                        { text: qsTr("Off"), value: "Off" },
                        { text: qsTr("Testing"), value: "Testing" },
                    ]
                    current: Preferences.all.betaUpdates ?? "Off"
                    onChosen: (v) => Preferences.set("betaUpdates", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: betaSheet.accepted()
            }
        ]
    }

    Sheet {
        id: confirm
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            close();
            Updates.install();
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            font.weight: 600
            text: page.count === 1 ? qsTr("Install 1 update?") : qsTr("Install %1 updates?").arg(page.count)
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.color.label.secondary
            text: qsTr("This updates the whole system. Some apps may need to restart afterwards.")
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 88
                onClicked: confirm.close()
            },
            PushButton {
                text: qsTr("Update Now")
                primary: true
                minimumWidth: 88
                onClicked: confirm.accepted()
            }
        ]
    }
}
