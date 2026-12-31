import QtQuick
import Ambrosia
import Settings

// Network, as macOS 26 System Settings lays it out: connected services,
// Firewall & VPN card, Other Services, and ⋯ v + ? Help footer.
Page {
    id: page

    readonly property bool firewallAvailable: Network.firewallBackend !== ""
    readonly property bool firewallOn: firewallAvailable && Network.firewallActive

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
            Accessible.name: qsTr("Firewall: ") + (!page.firewallAvailable ? qsTr("Not available") : page.firewallOn ? qsTr("Active") : qsTr("Inactive"))
            Keys.onSpacePressed: (event) => { firewallSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } firewallSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } firewallSheet.open = true; event.accepted = true; }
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
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                size: 26
                glyph: "firewall"
                tint: "orange"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48.5
                y: 10.5
                text: qsTr("Firewall")
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 49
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
                    text: !page.firewallAvailable ? qsTr("Not available") : page.firewallOn ? qsTr("Active") : qsTr("Inactive")
                }
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 7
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
    property string serviceOrderNotice: ""
    Item {
        visible: page.serviceOrderNotice !== ""
        width: Look.boxWidth
        height: visible ? 22 : 0
        Label {
            objectName: "networkServiceOrderNotice"
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            elide: Text.ElideRight
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: page.serviceOrderNotice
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
                objectName: "networkMoreBtn"
                onClicked: moreMenu.openUnder(moreButton)
            }
            HelpButton {}
        }
    }
    PopupMenu {
        id: moreMenu
        objectName: "networkMoreMenu"
        items: [
            { text: qsTr("Set Service Order…"), value: "order" },
            { text: qsTr("Add Service…"), value: "add" },
            { text: qsTr("Add VPN Configuration…"), value: "vpn" },
        ]
        onChosen: (value) => {
            if (value === "order") {
                page.serviceOrderNotice = "";
                const list = Network.orderedServices();
                serviceOrderDialog.services = list;
                serviceOrderDialog.selectedIndex = list.length > 0 ? 0 : -1;
                serviceOrderDialog.errorText = "";
                serviceOrderSheet.open = true;
            } else {
                App.openModule("kcm_networkmanagement");
            }
        }
    }

    Sheet {
        id: serviceOrderSheet
        objectName: "networkServiceOrderSheetHost"
        settings: page.settings
        sheetWidth: 359
        chromeless: true
        onOpenChanged: if (!open) serviceOrderDialog.errorText = ""
        onAccepted: serviceOrderDialog.accepted()
        Connections {
            target: Network
            function onServiceOrderDone(ok, message) {
                if (!serviceOrderSheet.open)
                    return;
                if (ok) {
                    page.serviceOrderNotice = message || "";
                    serviceOrderSheet.close();
                } else {
                    serviceOrderDialog.errorText = message || qsTr("Couldn't save service order.");
                }
            }
        }
        NetworkServiceOrderSheet {
            id: serviceOrderDialog
            objectName: "networkServiceOrderDialog"
            hostedInSheet: true
            dark: Look.dark
            onCancelled: serviceOrderSheet.close()
            onAccepted: {
                errorText = "";
                const ids = orderedIds();
                if (ids.length > 0)
                    Network.setServiceOrder(ids);
                else
                    serviceOrderSheet.close();
            }
        }
    }

    Sheet {
        id: firewallSheet
        objectName: "firewallSheet"
        settings: page.settings
        sheetWidth: 380
        below: 20
        onOpenChanged: if (!open && Network.clearFirewallError) Network.clearFirewallError()
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Firewall")
        }
        Label {
            objectName: "firewallErrorLabel"
            visible: (Network.firewallError || "") !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: Network.firewallError || ""
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Firewall")
                description: page.firewallAvailable
                    ? qsTr("Block unwanted incoming network connections (%1).").arg(Network.firewallBackend)
                    : qsTr("Not available (no firewall service installed).")
                Switch {
                    enabled: page.firewallAvailable
                    checked: page.firewallOn
                    onToggled: Network.setFirewallActive(!checked)
                }
            }
            FormRow {
                label: qsTr("Block all incoming connections")
                description: qsTr("Blocks all incoming connections except those required for basic internet services.")
                value: qsTr("Not available")
            }
            FormRow {
                label: qsTr("Enable stealth mode")
                description: qsTr("Do not respond to or acknowledge attempts to access this computer from the network by test applications using ICMP (such as Ping).")
                value: qsTr("Not available")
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
