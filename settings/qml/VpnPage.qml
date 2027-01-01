import QtQuick
import Ambrosia
import Settings

// Network's VPN, as System Settings has it: each VPN NetworkManager holds with
// its state and switch; ⓘ and + open KDE's connection editor, which knows every
// VPN's own settings. Left out: About VPNs & Privacy… (Apple's text), how long
// it's been connected (NetworkManager doesn't say) and the help button.
Page {
    id: page

    Box {
        Item {
            visible: Network.vpns.length === 0
            width: parent.width
            height: 36
            Label {
                anchors.centerIn: parent
                text: qsTr("No VPN Configurations")
                color: Theme.color.label.secondary
            }
        }
        Repeater {
            model: Network.vpns
            Item {
                id: vpn
                required property var modelData
                width: parent.width
                height: 52
                PaneIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    y: 10
                    size: 32
                    glyph: "network"
                    tint: "blue"
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 54
                    y: 10.5
                    anchors.right: toggle.left
                    anchors.rightMargin: 8
                    horizontalAlignment: Text.AlignLeft
                    text: vpn.modelData.name
                    elide: Text.ElideRight
                }
                StatusLine {
                    anchors.left: parent.left
                    anchors.leftMargin: 54
                    y: 28.5
                    state: vpn.modelData.state
                }
                Switch {
                    id: toggle
                    anchors.right: info.left
                    anchors.rightMargin: 12
                    y: 11
                    large: true
                    checked: vpn.modelData.state !== "disconnected"
                    onToggled: Network.setVpnActive(vpn.modelData.uuid, !checked)
                    Accessible.name: vpn.modelData.name
                }
                Glyph {
                    id: info
                    anchors.right: parent.right
                    anchors.rightMargin: 12.5
                    y: 11.5
                    name: "info"
                    size: 17
                    color: Theme.color.label.secondary
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("VPN Info")
                    Keys.onSpacePressed: (event) => { App.openModule("kcm_networkmanagement"); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } App.openModule("kcm_networkmanagement"); event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } App.openModule("kcm_networkmanagement"); event.accepted = true; }
                    Rectangle {
                        visible: info.activeFocus
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 4
                        color: "transparent"
                        border.width: 2
                        border.color: Look.focusRing
                    }
                    MouseArea { anchors.fill: parent; onClicked: App.openModule("kcm_networkmanagement") }
                }
            }
        }
    }
    Item {
        width: Look.boxWidth
        height: Look.popupHeight + 10
        PushButton {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            onWindow: true
            text: qsTr("About VPNs & Privacy…")
            onClicked: privacySheet.open = true
        }
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10
            Rectangle {
                id: addButton
                width: 60
                height: Look.popupHeight
                radius: Look.pushRadius
                color: addMouse.pressed ? Look.facePressed : Look.windowFace
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Add VPN Configuration")
                Keys.onSpacePressed: (event) => { addMenu.openUnder(addButton); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } addMenu.openUnder(addButton); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } addMenu.openUnder(addButton); event.accepted = true; }
                Keys.onDownPressed: (event) => { addMenu.openUnder(addButton); event.accepted = true; }
                border.width: addButton.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                border.color: addButton.activeFocus ? Look.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : "transparent")
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    name: "plus"
                    size: 13
                    color: Theme.color.label.primary
                }
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 38
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronDown"
                    size: 11
                    color: Theme.color.label.primary
                }
                MouseArea {
                    id: addMouse
                    anchors.fill: parent
                    onClicked: addMenu.openUnder(addButton)
                }
            }
            HelpButton {}
        }
    }

    PopupMenu {
        id: addMenu
        items: [
            { text: qsTr("Add WireGuard Configuration…"), value: "wg" },
            { text: qsTr("Add OpenVPN Configuration…"), value: "ovpn" },
            { text: qsTr("Add L2TP over IPSec Configuration…"), value: "l2tp" },
            { text: qsTr("Add IKEv2 Configuration…"), value: "ikev2" },
        ]
        onChosen: App.openModule("kcm_networkmanagement")
    }

    Sheet {
        id: privacySheet
        settings: page.settings
        sheetWidth: 400
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("VPNs & Privacy")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("A Virtual Private Network (VPN) routes your network traffic through a configured provider or private server. Network connections are managed by NetworkManager.")
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: privacySheet.accepted()
            }
        ]
    }
}
