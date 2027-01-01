import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// macOS 27.3 Golden Gate Mail flush edge-to-edge sidebar:
// full-bleed left pane (w=220, #2f2b28/#f0efee), 0.5 pt vertical hairline divider,
// traffic lights (20, 19) + inline sidebar toggle, Favorites, Smart Mailboxes, Accounts.
Item {
    id: sidebar

    required property Window window
    property string mailbox: "inbox"
    property int rev: 0
    property var smartMailboxes: []
    property var smartCountFn: null
    property var customMailboxes: []
    property var extraFavorites: []
    property string dragTargetKey: ""
    signal selectMailbox(string key)
    signal addAccountRequested()
    signal exportMailboxRequested()
    signal newMailboxRequested()
    signal deleteCustomMailboxRequested(string customId)
    signal newSmartMailboxRequested()
    signal editSmartMailboxRequested(string smartId)
    signal deleteSmartMailboxRequested(string smartId)
    signal removeFavoriteRequested(string favKey)

    function mailboxAt(sx, sy) {
        if (!visible || sx < 0 || sx > width)
            return "";
        const topY = sideFlick.y;
        const botY = sideFlick.y + sideFlick.height;
        if (sy < topY || sy > botY)
            return "";
        const pt = sidebar.mapToItem(col, sx, sy);
        const kids = col.children;
        for (let i = 0; i < kids.length; ++i) {
            const child = kids[i];
            if (!child || !child.visible || typeof child.key !== "string" || child.key === "")
                continue;
            if (pt.y >= child.y && pt.y < child.y + child.height)
                return child.key;
        }
        return "";
    }

    width: Look.sidebarWidth
    clip: true
    Accessible.role: Accessible.List
    Accessible.name: qsTr("Mailboxes")

    // Flush left-rounded backdrop matching the window's top-left & bottom-left corners
    Rectangle {
        x: sidebar.LayoutMirroring.enabled ? -Look.windowRadius : 0
        y: 0
        width: parent.width + Look.windowRadius
        height: parent.height
        radius: sidebar.window.visibility === Window.Maximized ? 0 : Look.windowRadius
        color: Look.sidebarFill
    }

    // Crisp macOS 27.3 0.5 pt vertical hairline separating sidebar from message list
    Rectangle {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 0.5
        color: Look.sidebarRim
        z: 10
    }

    Item {
        id: card
        anchors.fill: parent
        clip: true

        Item {
            id: topZone
            width: parent.width
            height: 52
            DragHandler { onActiveChanged: if (active) sidebar.window.startSystemMove() }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(sidebar.window) }
            TrafficLights { anchors.left: parent.left; anchors.leftMargin: 20; y: 19; window: sidebar.window }
            Capsule {
                id: sidebarToggleBtn
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                width: 32
                height: 32
                Item {
                    anchors.fill: parent
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Hide Sidebar")
                    Keys.onSpacePressed: (event) => { sidebar.window.sidebarShown = false; event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sidebar.window.sidebarShown = false; event.accepted = true; }
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 2; radius: 14
                        color: stMouse.pressed ? (Look.dark ? "#28ffffff" : "#16000000")
                             : stMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#0b000000") : "transparent"
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: "sidebar"
                        width: 16
                        height: 16
                        color: Look.ink
                    }
                    MouseArea {
                        id: stMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: sidebar.window.sidebarShown = false
                    }
                }
            }
        }

        component BoxRow: Rectangle {
            id: br
            property string key: ""
            property string iconName: ""
            property string label: ""
            property int badgeCount: 0
            readonly property bool selected: sidebar.mailbox === key
            readonly property bool dropHot: sidebar.dragTargetKey !== "" && sidebar.dragTargetKey === key

            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            height: 31
            radius: 10
            color: dropHot ? Qt.alpha(Look.accent, 0.16)
                 : selected ? Look.selectedSidebar
                 : (bm.containsMouse ? Look.hoverRow : "transparent")
            border.width: dropHot ? 1.5 : 0
            border.color: Look.accent
            activeFocusOnTab: true
            Accessible.role: Accessible.ListItem
            Accessible.name: br.badgeCount > 0 ? qsTr("%1, %2 unread").arg(br.label).arg(br.badgeCount) : br.label
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    sidebar.selectMailbox(br.key);
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: br.activeFocus && br.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 12; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }

            Row {
                anchors { left: parent.left; leftMargin: 10; right: countLbl.visible ? countLbl.left : parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                spacing: 8
                Glyph {
                    visible: br.key !== "vip"
                    name: br.iconName
                    width: 16
                    height: 16
                    color: br.key === "flagged" ? (Look.dark ? "#ff9f0a" : "#ff9500") : Look.accent
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: br.key === "vip"
                    width: 16
                    horizontalAlignment: Text.AlignHCenter
                    text: "★"
                    font.family: Theme.uiFont
                    font.pixelSize: 14
                    color: Look.dark ? "#ffd60a" : "#f5a623"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    text: br.label
                    textFormat: Text.PlainText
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
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        sidebar.selectMailbox(br.key);
                        boxMenu.targetBox = br.key;
                        boxMenu.open();
                    }
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        sidebar.selectMailbox(br.key);
                }
                onDoubleClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && br.key.startsWith("smart:"))
                        sidebar.editSmartMailboxRequested(br.key.slice(6));
                }
            }
        }

        component SectionHead: Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.rightMargin: 18
            topPadding: 14
            bottomPadding: 4
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Look.tertiary
            renderType: Text.NativeRendering
        }

        Flickable {
            id: sideFlick
            anchors { top: topZone.bottom; left: parent.left; right: parent.right; bottom: bottomBar.top }
            contentHeight: col.implicitHeight + 12
            clip: true

            Column {
                id: col
                width: parent.width
                spacing: 1

                SectionHead { text: qsTr("Favorites"); topPadding: 2 }
                BoxRow { key: "inbox";   iconName: "inbox";   label: qsTr("Inbox");      badgeCount: (sidebar.rev, MailStore.countFor("inbox", true)) }
                BoxRow { key: "vip";     iconName: "flag";    label: qsTr("VIPs");       badgeCount: (sidebar.rev, MailStore.countFor("vip", true)) }
                BoxRow { key: "drafts";  iconName: "drafts";  label: qsTr("All Drafts"); badgeCount: (sidebar.rev, MailStore.countFor("drafts", false)) }
                BoxRow { key: "sent";    iconName: "sent";    label: qsTr("Sent");       badgeCount: 0 }
                BoxRow { key: "flagged"; iconName: "flag";    label: qsTr("Flagged");    badgeCount: (sidebar.rev, MailStore.countFor("flagged", false)) }
                BoxRow { key: "archive"; iconName: "archive"; label: qsTr("Archive");    badgeCount: 0 }
                BoxRow { key: "junk";    iconName: "junk";    label: qsTr("Junk");       badgeCount: 0 }
                BoxRow { key: "trash";   iconName: "trash";   label: qsTr("Trash");      badgeCount: 0 }
                Repeater {
                    model: sidebar.extraFavorites
                    BoxRow {
                        required property var modelData
                        key: modelData.key || ""
                        iconName: modelData.icon || "folder"
                        label: modelData.label || qsTr("Favorite")
                        badgeCount: (sidebar.rev, modelData.key && !modelData.key.startsWith("smart:") ? MailStore.countFor(modelData.key, true) : 0)
                    }
                }

                SectionHead { text: qsTr("Smart Mailboxes") }
                BoxRow { key: "unread";  iconName: "inbox";   label: qsTr("Unread"); badgeCount: (sidebar.rev, MailStore.countFor("unread", true)) }
                Repeater {
                    model: sidebar.smartMailboxes
                    BoxRow {
                        required property var modelData
                        key: "smart:" + modelData.id
                        iconName: "smart"
                        label: modelData.name || qsTr("Smart Mailbox")
                        badgeCount: (sidebar.rev, sidebar.smartCountFn ? sidebar.smartCountFn(modelData) : 0)
                    }
                }

                SectionHead { text: qsTr("On My Computer") }
                BoxRow { key: "account:On My Computer"; iconName: "folder"; label: qsTr("On My Computer"); badgeCount: (sidebar.rev, MailStore.countFor("account:On My Computer", false)) }

                Repeater {
                    model: sidebar.customMailboxes
                    BoxRow {
                        required property var modelData
                        key: "custom:" + modelData.id
                        iconName: "folder"
                        label: modelData.name || qsTr("Mailbox")
                        badgeCount: (sidebar.rev, MailStore.countFor("custom:" + modelData.id, true))
                    }
                }

                Repeater {
                    model: MailStore.accounts
                    BoxRow {
                        required property var modelData
                        key: "account:" + modelData.name
                        iconName: "folder"
                        label: MailStore.displayAccountName(modelData.name)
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
                    text: qsTr("+ Add Account…")
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.accent
                    renderType: Text.NativeRendering
                }
                MouseArea { id: addM; anchors.fill: parent; hoverEnabled: true; onClicked: sidebar.addAccountRequested() }
            }
        }
    }

    Platform.Menu {
        id: boxMenu
        property string targetBox: "inbox"
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        readonly property bool isSmart: targetBox.startsWith("smart:")
        readonly property string smartId: isSmart ? targetBox.slice(6) : ""
        readonly property bool isCustom: targetBox.startsWith("custom:")
        readonly property string customId: isCustom ? targetBox.slice(7) : ""
        readonly property bool isExtraFav: (sidebar.extraFavorites || []).some(f => f.key === targetBox)

        Platform.MenuItem {
            visible: boxMenu.isExtraFav
            text: qsTr("Remove from Favorites")
            onTriggered: sidebar.removeFavoriteRequested(boxMenu.targetBox)
        }

        Platform.MenuItem {
            visible: boxMenu.isSmart
            text: qsTr("Edit Smart Mailbox…")
            onTriggered: sidebar.editSmartMailboxRequested(boxMenu.smartId)
        }
        Platform.MenuItem {
            visible: boxMenu.isSmart
            text: qsTr("Delete Smart Mailbox")
            onTriggered: sidebar.deleteSmartMailboxRequested(boxMenu.smartId)
        }
        Platform.MenuItem {
            visible: boxMenu.isCustom
            text: qsTr("Delete Mailbox")
            onTriggered: sidebar.deleteCustomMailboxRequested(boxMenu.customId)
        }
        Platform.MenuSeparator { visible: boxMenu.isSmart || boxMenu.isCustom }
        Platform.MenuItem { text: qsTr("New Mailbox…"); onTriggered: sidebar.newMailboxRequested() }
        Platform.MenuItem { text: qsTr("New Smart Mailbox…"); onTriggered: sidebar.newSmartMailboxRequested() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Get New Mail"); onTriggered: MailStore.syncAll() }
        Platform.MenuItem { text: qsTr("Mark All Messages as Read"); visible: !boxMenu.isSmart; onTriggered: MailStore.markAllRead(boxMenu.targetBox) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Export Mailbox…"); onTriggered: sidebar.exportMailboxRequested() }
        Platform.MenuSeparator { visible: boxMenu.targetBox === "trash" }
        Platform.MenuItem {
            visible: boxMenu.targetBox === "trash"
            text: qsTr("Erase Deleted Items")
            enabled: MailStore.countFor("trash", false) > 0
            onTriggered: MailStore.emptyTrash()
        }
    }
}
