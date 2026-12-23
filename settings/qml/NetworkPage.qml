import QtQuick
import Ambrosia
import Settings

// Network, as macOS 26 System Settings lays it out: connected services,
// Firewall & VPN card, Other Services, and ⋯ v + ? Help footer.
Page {
    id: page

    readonly property bool firewallOn: Network.firewallBackend !== "" ? Network.firewallActive : (Preferences.all.firewallEnabled ?? false)

    Component.onCompleted: Network.readFirewall()

    Box {
        visible: Network.connected.length > 0
        Repeater {
            model: Network.connected
            ServiceRow {
                required property var modelData
                settings: page.settings
                service: modelData
            }
        }
    }
    Box {
        ServiceRow {
            visible: Network.vpn.state !== undefined
            settings: page.settings
            service: ({ name: qsTr("VPN"), kind: "vpn", state: Network.vpn.state ?? "" })
        }
        Item {
            id: firewallRow
            width: parent.width
            height: 52
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Firewall: ") + (page.firewallOn ? qsTr("Active") : qsTr("Inactive"))
            Keys.onSpacePressed: (event) => { firewallSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { firewallSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { firewallSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: firewallRow.activeFocus
                anchors.fill: parent
                anchors.margins: 2
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Look.focusRing
            }
            PaneIcon {
                x: 11
                y: 12
                size: 26
                glyph: "firewall"
                tint: "orange"
            }
            Label {
                x: 48.5
                y: 10.5
                text: qsTr("Firewall")
            }
            Row {
                x: 49
                y: 28.5
                spacing: 5
                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: page.firewallOn ? "#28cd41" : (Look.dark ? "#7d7b7a" : "#9c9c9c")
                }
                Label {
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: page.firewallOn ? qsTr("Active") : qsTr("Inactive")
                }
            }
            Glyph {
                x: parent.width - 21
                y: 19.5
                name: "chevronRight"
                size: 14
                color: Theme.color.label.tertiary
            }
            MouseArea {
                anchors.fill: parent
                onClicked: firewallSheet.open = true
            }
        }
    }

    SectionHeading {
        visible: othersBox.visible
        first: false
        text: qsTr("Other Services")
    }
    Box {
        id: othersBox
        visible: Network.others.length > 0
        Repeater {
            model: Network.others
            ServiceRow {
                required property var modelData
                settings: page.settings
                service: modelData
            }
        }
    }
    Item {
        width: Look.boxWidth
        height: Look.popupHeight + 10
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10
            MoreButton {
                id: moreButton
                onClicked: moreMenu.openUnder(moreButton)
            }
            HelpButton {}
        }
    }
    PopupMenu {
        id: moreMenu
        items: [
            { text: qsTr("Add Service…"), value: "add" },
            { text: qsTr("Add VPN Configuration…"), value: "vpn" },
        ]
        onChosen: App.openModule("kcm_networkmanagement")
    }

    Sheet {
        id: firewallSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Firewall")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Firewall")
                description: Network.firewallBackend !== ""
                    ? qsTr("Block unwanted incoming network connections (%1).").arg(Network.firewallBackend)
                    : qsTr("Block unwanted incoming network connections.")
                Switch {
                    checked: page.firewallOn
                    onToggled: {
                        const next = !checked;
                        Preferences.set("firewallEnabled", next);
                        Network.setFirewallActive(next);
                    }
                }
            }
            FormRow {
                label: qsTr("Block all incoming connections")
                description: qsTr("Blocks all incoming connections except those required for basic internet services.")
                Switch {
                    enabled: page.firewallOn
                    checked: Preferences.all.firewallBlockAll ?? false
                    onToggled: Preferences.set("firewallBlockAll", !checked)
                }
            }
            FormRow {
                label: qsTr("Enable stealth mode")
                description: qsTr("Do not respond to or acknowledge attempts to access this computer from the network by test applications using ICMP (such as Ping).")
                Switch {
                    enabled: page.firewallOn
                    checked: Preferences.all.firewallStealth ?? false
                    onToggled: Preferences.set("firewallStealth", !checked)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: firewallSheet.accepted()
            }
        ]
    }
}
