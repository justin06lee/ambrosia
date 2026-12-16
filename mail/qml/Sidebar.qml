import QtQuick
import Ambrosia
import Mail

// macOS 26.6.2 Mail floating rounded Liquid Glass sidebar card:
// x=8, y=8, w=204, radius=18, feathered shadow, traffic lights + inline sidebar toggle,
// Favorites (Inbox, All Drafts, Sent, Flagged, Archive, Junk, Trash), Smart Mailboxes, Accounts.
Item {
    id: sidebar

    required property Window window
    property string mailbox: "inbox"
    property int rev: 0
    signal selectMailbox(string key)
    signal addAccountRequested()

    width: Look.sidebarWidth + 2 * Look.sidebarInset

    Repeater {
        model: [
            { dy: 12, pad: 10, a: Look.dark ? 0.24 : 0.05 },
            { dy: 6,  pad: 5,  a: Look.dark ? 0.22 : 0.06 },
            { dy: 2,  pad: 2,  a: Look.dark ? 0.18 : 0.05 },
            { dy: 1,  pad: 0,  a: Look.dark ? 0.14 : 0.04 },
        ]
        Rectangle {
            required property var modelData
            x: card.x - modelData.pad
            y: card.y + modelData.dy - modelData.pad
            width: card.width + 2 * modelData.pad
            height: card.height + 2 * modelData.pad
            radius: Look.sidebarRadius + modelData.pad
            color: Qt.rgba(0, 0, 0, modelData.a)
        }
    }

    Rectangle {
        id: card
        x: Look.sidebarInset
        y: Look.sidebarInset
        width: Look.sidebarWidth
        height: parent.height - 2 * Look.sidebarInset
        radius: Look.sidebarRadius
        color: Look.sidebarFill
        border.width: 0.5
        border.color: Look.sidebarRim
        clip: true

        Item {
            id: topZone
            width: parent.width
            height: 44
            DragHandler { onActiveChanged: if (active) sidebar.window.startSystemMove() }
            TrafficLights { x: 11; y: 11; window: sidebar.window }
            Glyph {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                name: "sidebar"
                width: 17
                height: 17
                color: Look.secondary
            }
        }

        component BoxRow: Rectangle {
            id: br
            property string key: ""
            property string iconName: ""
            property string label: ""
            property int badgeCount: 0
            readonly property bool selected: sidebar.mailbox === key

            x: 10
            width: card.width - 20
            height: 31
            radius: 10
            color: selected ? Look.selectedSidebar : (bm.containsMouse ? Look.hoverRow : "transparent")

            Row {
                anchors { left: parent.left; leftMargin: 10; right: countLbl.visible ? countLbl.left : parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                spacing: 8
                Glyph {
                    name: br.iconName
                    width: 16
                    height: 16
                    color: br.key === "flagged" ? (Look.dark ? "#ff9f0a" : "#ff9500") : Look.accent
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: br.label
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: br.selected ? Font.DemiBold : Font.Medium
                    color: Look.ink
                    elide: Text.ElideRight
                    width: parent.width - 24
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }

            Text {
                id: countLbl
                visible: br.badgeCount > 0
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                text: String(br.badgeCount)
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                font.features: ({ "tnum": 1 })
                color: br.selected ? Look.ink : Look.secondary
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: bm
                anchors.fill: parent
                hoverEnabled: true
                onClicked: sidebar.selectMailbox(br.key)
            }
        }

        component SectionHead: Text {
            x: 18
            topPadding: 14
            bottomPadding: 4
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Look.tertiary
            renderType: Text.NativeRendering
        }

        Flickable {
            anchors { top: topZone.bottom; left: parent.left; right: parent.right; bottom: bottomBar.top }
            contentHeight: col.implicitHeight + 12
            clip: true

            Column {
                id: col
                width: parent.width
                spacing: 1

                SectionHead { text: "Favorites"; topPadding: 2 }
                BoxRow { key: "inbox";   iconName: "inbox";   label: "Inbox";      badgeCount: (sidebar.rev, MailStore.countFor("inbox", true)) }
                BoxRow { key: "drafts";  iconName: "drafts";  label: "All Drafts"; badgeCount: (sidebar.rev, MailStore.countFor("drafts", false)) }
                BoxRow { key: "sent";    iconName: "sent";    label: "Sent";       badgeCount: 0 }
                BoxRow { key: "flagged"; iconName: "flag";    label: "Flagged";    badgeCount: (sidebar.rev, MailStore.countFor("flagged", false)) }
                BoxRow { key: "archive"; iconName: "archive"; label: "Archive";    badgeCount: 0 }
                BoxRow { key: "junk";    iconName: "junk";    label: "Junk";       badgeCount: 0 }
                BoxRow { key: "trash";   iconName: "trash";   label: "Trash";      badgeCount: 0 }

                SectionHead { text: "Smart Mailboxes" }
                BoxRow { key: "unread";  iconName: "inbox";   label: "Unread";     badgeCount: (sidebar.rev, MailStore.countFor("unread", true)) }

                SectionHead { text: "On My Mac" }
                BoxRow { key: "account:On My Mac"; iconName: "folder"; label: "On My Mac"; badgeCount: (sidebar.rev, MailStore.countFor("account:On My Mac", false)) }

                Repeater {
                    model: MailStore.accounts
                    BoxRow {
                        required property var modelData
                        key: "account:" + modelData.name
                        iconName: "folder"
                        label: modelData.name
                        badgeCount: (sidebar.rev, MailStore.countFor("account:" + modelData.name, false))
                    }
                }
            }
        }

        Item {
            id: bottomBar
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 40
            Rectangle {
                anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12; verticalCenter: parent.verticalCenter }
                height: 28; radius: 14
                color: addM.containsMouse ? Look.hoverRow : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: "+ Add Account…"
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.accent
                    renderType: Text.NativeRendering
                }
                MouseArea { id: addM; anchors.fill: parent; hoverEnabled: true; onClicked: sidebar.addAccountRequested() }
            }
        }
    }
}
