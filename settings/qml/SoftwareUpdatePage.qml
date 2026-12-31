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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                size: 28
                glyph: (page.count === 0 && Updates.state !== "failed") ? "check" : "update"
                tint: (page.count === 0 && Updates.state !== "failed") ? "green" : "gray"
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: page.busy ? Look.boxPadding : Look.boxPadding + 28 + 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: actionRow.left
                anchors.rightMargin: 12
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
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                    objectName: "swUpdateNowBtn"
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                text: qsTr("Automatic Updates")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 37.5
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                text: qsTr("Beta Updates")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
        id: confirm
        objectName: "swUpdatePromptSheetHost"
        settings: page.settings
        sheetWidth: 480
        chromeless: true
        onAccepted: {
            close();
            Updates.install();
        }
        SoftwareUpdatePromptSheet {
            objectName: "swUpdatePromptDialog"
            hostedInSheet: true
            dark: Look.dark
            heading: page.count === 1 ? qsTr("Install 1 update?") : qsTr("Install %1 updates?").arg(page.count)
            detailText: {
                const names = Updates.packages.slice(0, 4).map(p => p.name).join(", ");
                const more = page.count > 4 ? qsTr(" and %1 more").arg(page.count - 4) : "";
                return names !== ""
                    ? qsTr("Packages to update: %1%2. Some apps may need to restart afterwards.").arg(names).arg(more)
                    : qsTr("This updates the whole system. Some apps may need to restart afterwards.");
            }
            notNowLabel: qsTr("Not Now")
            installLabel: qsTr("Install")
            onHelpRequested: if (page.settings && page.settings.showHelp) page.settings.showHelp(qsTr("Software Update"), qsTr("Updates are installed through PackageKit and your system package manager."))
            onDeferred: confirm.close()
            onInstallClicked: confirm.accepted()
        }
    }
}
