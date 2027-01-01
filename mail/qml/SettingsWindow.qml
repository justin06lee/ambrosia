import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Mail Settings (Mail ▸ Settings…, ⌘,), calibrated to macOS 27.3 Golden Gate
// PreferencesWindow true-sRGB palette (5 tabs: General, Accounts, Fonts & Colors,
// Viewing, Composing).
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    wide: 547
    ground: dark ? "#292623" : "#ffffff"
    strip: dark ? "#312e2d" : "#ffffff"
    hairline: dark ? "#3a3837" : "#e8e8e8"
    tabs: [
        { title: qsTr("General"), glyph: "gear", page: general },
        { title: qsTr("Accounts"), glyph: "accounts", page: accounts },
        { title: qsTr("Fonts & Colors"), glyph: "page", page: fontsColors },
        { title: qsTr("Viewing"), glyph: "sidebar", page: viewing },
        { title: qsTr("Composing"), glyph: "document", page: composing },
    ]

    readonly property color btnFace: dark ? "#3b3938" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4846" : "#dcdcdc"
    readonly property color fieldBg: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: dark ? "#3a3837" : "#e0e0e0"
    readonly property color quoteRim: dark ? "#474643" : "#eaeaea"
    readonly property color chkOff: dark ? "#41403d" : "#e9e9e9"

    component Label13: Text {
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component Caption11: Text {
        color: settings.colors.label.secondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    component RightLabel: Text {
        property real rightEdge: 198
        property real topY: 0
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: rightEdge - 12
        y: topY
        horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
        elide: Text.ElideRight
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component FlatButton: Rectangle {
        id: fb
        property string text: ""
        signal clicked()
        height: 24
        radius: 6
        color: ma.pressed ? settings.btnPressed : settings.btnFace
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: settings.dark ? "#9a9a9a" : "#444444"
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: text
        Keys.onSpacePressed: if (enabled) fb.clicked()
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) fb.clicked(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) fb.clicked(); }
        Rectangle {
            visible: fb.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: fb.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: Qt.alpha(Theme.accent.bg, 0.65)
        }
        Text {
            anchors.centerIn: parent
            text: fb.text
            color: settings.colors.label.primary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: fb.clicked()
        }
    }

    component Check: PrefCheck {
        dark: settings.dark
        front: settings.looksActive
        offFill: settings.chkOff
    }

    component Radio: PrefRadio {
        dark: settings.dark
        front: settings.looksActive
    }

    component Popup: PrefPopup {
        dark: settings.dark
        color: settings.btnFace
        height: 24
    }

    component HelpCircle: Rectangle {
        id: helpBtn
        property string helpTitle: qsTr("Mail Help")
        property string helpBody: ""
        width: 24; height: 24; radius: 12
        color: helpArea.containsMouse ? Qt.lighter(settings.btnFace, settings.dark ? 1.2 : 0.94) : settings.btnFace
        Accessible.role: Accessible.Button
        Accessible.name: helpTitle
        Text {
            anchors.centerIn: parent
            text: "?"
            color: settings.colors.label.primary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 500
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: helpArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: settings.showHelp(helpBtn.helpTitle, helpBtn.helpBody)
        }
    }

    // Tab 1: General
    Component {
        id: general
        Item {
            implicitHeight: 276

            RightLabel { rightEdge: 205; topY: 24; text: qsTr("Check for new messages:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 20; width: 220
                items: [
                    { text: qsTr("Automatically"), value: "auto" },
                    { text: qsTr("Every minute"), value: "1m" },
                    { text: qsTr("Every 5 minutes"), value: "5m" },
                    { text: qsTr("Every 15 minutes"), value: "15m" },
                    { text: qsTr("Every hour"), value: "60m" },
                    { text: qsTr("Manually"), value: "manual" },
                ]
                current: Prefs.checkInterval
                onChosen: (v) => Prefs.checkInterval = v
            }

            RightLabel { rightEdge: 205; topY: 60; text: qsTr("New messages sound:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 56; width: 220
                items: [
                    { text: qsTr("None"), value: "none" },
                    { text: qsTr("New Messages Sound"), value: "new-mail" },
                    { text: "Boop", value: "boop" },
                    { text: "Breeze", value: "breeze" },
                    { text: "Bubble", value: "bubble" },
                    { text: "Crystal", value: "crystal" },
                    { text: "Funky", value: "funky" },
                    { text: "Heroine", value: "heroine" },
                    { text: "Jump", value: "jump" },
                    { text: "Mezzo", value: "mezzo" },
                    { text: "Pebble", value: "pebble" },
                    { text: "Pluck", value: "pluck" },
                    { text: "Pong", value: "pong" },
                    { text: "Sonar", value: "sonar" },
                    { text: "Sonumi", value: "sonumi" },
                    { text: "Submerge", value: "submerge" },
                ]
                current: Prefs.newMailSound
                onChosen: (v) => {
                    Prefs.newMailSound = v;
                    App.playNewMailSound(v);
                }
            }

            RightLabel { rightEdge: 205; topY: 96; text: qsTr("Dock unread count:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 92; width: 220
                items: [
                    { text: qsTr("Inbox Only"), value: "inbox" },
                    { text: qsTr("All Mailboxes"), value: "all" },
                    { text: qsTr("Off"), value: "off" },
                ]
                current: Prefs.dockBadge
                onChosen: (v) => Prefs.dockBadge = v
            }

            RightLabel { rightEdge: 205; topY: 132; text: qsTr("Downloads folder:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 128; width: 220
                items: {
                    const presets = [
                        { text: qsTr("Downloads"), value: "~/Downloads" },
                        { text: qsTr("Desktop"), value: "~/Desktop" },
                        { text: qsTr("Documents"), value: "~/Documents" },
                    ];
                    const cur = Prefs.downloadsFolder || "~/Downloads";
                    if (!presets.some(p => p.value === cur)) {
                        const parts = cur.replace(/\/+$/, "").split("/");
                        const base = parts[parts.length - 1] || cur;
                        presets.push({ text: base, value: cur });
                    }
                    presets.push({ text: qsTr("Other…"), value: "__other__" });
                    return presets;
                }
                current: Prefs.downloadsFolder
                onChosen: (v) => {
                    if (v === "__other__")
                        App.chooseDownloadsFolder(settings, Prefs.downloadsFolder);
                    else
                        Prefs.downloadsFolder = v;
                }
            }
            Connections {
                target: App
                function onDownloadsFolderChosen(path) {
                    if (path) Prefs.downloadsFolder = path;
                }
            }

            RightLabel { rightEdge: 205; topY: 168; text: qsTr("Focus filter:") }
            Popup {
                objectName: "mailFocusFilterModePopup"
                anchors.left: parent.left; anchors.leftMargin: 213; y: 164; width: 220
                items: {
                    const list = [
                        { text: qsTr("Off"), value: "" },
                        { text: qsTr("Do Not Disturb"), value: "Do Not Disturb" },
                        { text: qsTr("Work"), value: "Work" },
                        { text: qsTr("Personal"), value: "Personal" },
                        { text: qsTr("Sleep"), value: "Sleep" },
                        { text: qsTr("Reduce Interruptions"), value: "Reduce Interruptions" },
                    ];
                    const seen = new Set(list.map(x => x.value));
                    for (const name of (App.customFocusModes || [])) {
                        const clean = String(name || "").trim();
                        if (clean !== "" && !seen.has(clean)) {
                            seen.add(clean);
                            list.push({ text: clean, value: clean });
                        }
                    }
                    const cur = String(Prefs.focusFilterFocusMode || "").trim();
                    if (cur !== "" && !seen.has(cur))
                        list.push({ text: cur, value: cur });
                    return list;
                }
                current: Prefs.focusFilterFocusMode
                onChosen: (v) => Prefs.focusFilterFocusMode = v
            }

            RightLabel { rightEdge: 205; topY: 204; text: qsTr("Focus shows:"); opacity: Prefs.focusFilterFocusMode !== "" ? 1.0 : 0.45 }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 200; width: 220
                enabled: Prefs.focusFilterFocusMode !== ""
                opacity: enabled ? 1.0 : 0.45
                items: {
                    const list = [{ text: qsTr("VIPs & Flagged"), value: "vip" }];
                    for (const acc of (MailStore.accounts || [])) {
                        if (acc && acc.id)
                            list.push({ text: acc.name || acc.email || acc.id, value: "account:" + acc.id });
                    }
                    return list;
                }
                current: Prefs.focusFilterScope
                onChosen: (v) => Prefs.focusFilterScope = v
            }

            RightLabel { rightEdge: 205; topY: 238; text: qsTr("Follow Up:"); opacity: 0.45 }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 213; y: 238
                text: qsTr("Enable message follow up suggestions")
                checked: false
                enabled: false // Unavailable: message follow-up suggestions are not implemented
            }

            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 232
                helpTitle: qsTr("General Mail Settings")
                helpBody: qsTr("Choose how often Mail checks for new messages, which sound plays when new mail arrives, how Dock unread counts are calculated, where downloaded attachments are saved, and whether a Focus filter applies.")
            }
        }
    }

    // Tab 2: Accounts
    Component {
        id: accounts
        Item {
            implicitHeight: 276

            Label13 {
                anchors.left: parent.left; anchors.leftMargin: 24; y: 22
                text: qsTr("Mail Accounts")
                font.weight: 600
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 24; anchors.right: parent.right; anchors.rightMargin: 24; y: 48
                height: 156
                radius: 8
                color: settings.dark ? "#282828" : "#f9f9f9"
                border.width: 1
                border.color: settings.quoteRim
                ListView {
                    anchors.fill: parent
                    anchors.margins: 6
                    model: MailStore.accounts
                                ScrollKeeper { scopeKey: "accounts" }
                    clip: true
                    delegate: Item {
                        required property var modelData
                        width: ListView.view.width
                        height: 36
                        Label13 {
                            anchors.left: parent.left; anchors.leftMargin: 10; y: 4
                            text: modelData.name || modelData.email || qsTr("Account")
                            font.weight: 500
                        }
                        Caption11 {
                            anchors.left: parent.left; anchors.leftMargin: 10; y: 20
                            text: modelData.email || ""
                        }
                    }
                }
                Label13 {
                    visible: MailStore.accounts.length === 0
                    anchors.centerIn: parent
                    text: qsTr("No Accounts Configured")
                    color: settings.colors.label.secondary
                }
            }
            FlatButton {
                id: syncAllMailBtn
                anchors.left: parent.left; anchors.leftMargin: 24; y: 216
                width: 112
                text: qsTr("Sync All Mail")
                onClicked: MailStore.syncAll()
            }
            FlatButton {
                objectName: "mailEditSmtpBtn"
                anchors.left: syncAllMailBtn.right; anchors.leftMargin: 10; y: 216
                width: 168
                text: qsTr("Edit SMTP Server List…")
                enabled: (MailStore.accounts || []).length > 0
                opacity: enabled ? 1.0 : 0.45
                onClicked: settings.openSmtpServerList()
            }
            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 232
                helpTitle: qsTr("Mail Accounts")
                helpBody: qsTr("View configured IMAP and local mail accounts. Click Sync All Mail to fetch new messages immediately, or add and edit accounts from Mail ▸ Add Account…")
            }
        }
    }

    // Tab 3: Fonts & Colors (547x301 pt, measured from FontsAndColorsPreferences.nib)
    Component {
        id: fontsColors
        Item {
            implicitHeight: 301

            readonly property var quotePalette: [
                { text: qsTr("Blue"), value: "blue", hex: "#007aff" },
                { text: qsTr("Green"), value: "green", hex: "#34c759" },
                { text: qsTr("Magenta"), value: "magenta", hex: "#ff2d55" },
                { text: qsTr("Purple"), value: "purple", hex: "#af52de" },
                { text: qsTr("Orange"), value: "orange", hex: "#ff9500" },
            ]
            function quoteHex(val) {
                for (let i = 0; i < quotePalette.length; i++)
                    if (quotePalette[i].value === val) return quotePalette[i].hex;
                return settings.colors.label.primary;
            }

            component FontBox: Rectangle {
                property string labelText: ""
                width: 314.5; height: 24; radius: 6
                color: settings.fieldBg
                border.width: 1
                border.color: settings.fieldRim
                Label13 {
                    anchors.centerIn: parent
                    text: parent.labelText
                }
            }

            readonly property var listFontPresets: ["Inter 12", "Inter 13", "Inter 14", "SF Pro 12", "SF Pro 13", "Helvetica Neue 12"]
            readonly property var msgFontPresets: ["Helvetica 12", "Inter 13", "Inter 14", "SF Pro 13", "Georgia 14", "Helvetica Neue 13"]
            readonly property var fixedFontPresets: ["Menlo 11", "Menlo 12", "JetBrains Mono 12", "SF Mono 12", "Fira Code 12"]
            function fontItemsWithCurrent(list, current) {
                const cur = String(current || "").trim();
                return cur !== "" && list.indexOf(cur) < 0 ? [cur].concat(list) : list;
            }

            RightLabel { rightEdge: 128; topY: 23; text: qsTr("Message list font:") }
            FontBox {
                id: listFontBox
                anchors.left: parent.left; anchors.leftMargin: 134; y: 19; labelText: Prefs.listFont
                PopupButton {
                    id: listFontPopup
                    objectName: "mailListFontPopup"
                    anchors.fill: parent
                    opacity: 0
                    activeFocusOnTab: false
                    dark: settings.dark
                    accessibleLabel: qsTr("Message list font")
                    items: fontsColorsPage.fontItemsWithCurrent(fontsColorsPage.listFontPresets, Prefs.listFont)
                    current: Prefs.listFont
                    onChosen: (v) => Prefs.listFont = String(v || Prefs.listFont)
                    onMenuOpenChanged: if (!menuOpen) listFontSelectBtn.forceActiveFocus()
                }
            }
            FlatButton {
                id: listFontSelectBtn
                objectName: "mailListFontSelectBtn"
                anchors.left: listFontBox.right; anchors.leftMargin: 8; y: 19; width: 72.5; text: qsTr("Select…")
                onClicked: listFontPopup.open()
            }

            RightLabel { rightEdge: 128; topY: 58; text: qsTr("Message font:") }
            FontBox {
                id: msgFontBox
                anchors.left: parent.left; anchors.leftMargin: 134; y: 54; labelText: Prefs.messageFont
                PopupButton {
                    id: msgFontPopup
                    objectName: "mailMsgFontPopup"
                    anchors.fill: parent
                    opacity: 0
                    activeFocusOnTab: false
                    dark: settings.dark
                    accessibleLabel: qsTr("Message font")
                    items: fontsColorsPage.fontItemsWithCurrent(fontsColorsPage.msgFontPresets, Prefs.messageFont)
                    current: Prefs.messageFont
                    onChosen: (v) => Prefs.messageFont = String(v || Prefs.messageFont)
                    onMenuOpenChanged: if (!menuOpen) msgFontSelectBtn.forceActiveFocus()
                }
            }
            FlatButton {
                id: msgFontSelectBtn
                objectName: "mailMsgFontSelectBtn"
                anchors.left: msgFontBox.right; anchors.leftMargin: 8; y: 54; width: 72.5; text: qsTr("Select…")
                onClicked: msgFontPopup.open()
            }

            RightLabel { rightEdge: 128; topY: 93; text: qsTr("Fixed-width font:") }
            FontBox {
                id: fixedFontBox
                anchors.left: parent.left; anchors.leftMargin: 134; y: 89; labelText: Prefs.fixedFont
                PopupButton {
                    id: fixedFontPopup
                    objectName: "mailFixedFontPopup"
                    anchors.fill: parent
                    opacity: 0
                    activeFocusOnTab: false
                    dark: settings.dark
                    accessibleLabel: qsTr("Fixed-width font")
                    items: fontsColorsPage.fontItemsWithCurrent(fontsColorsPage.fixedFontPresets, Prefs.fixedFont)
                    current: Prefs.fixedFont
                    onChosen: (v) => Prefs.fixedFont = String(v || Prefs.fixedFont)
                    onMenuOpenChanged: if (!menuOpen) fixedFontSelectBtn.forceActiveFocus()
                }
            }
            FlatButton {
                id: fixedFontSelectBtn
                objectName: "mailFixedFontSelectBtn"
                anchors.left: fixedFontBox.right; anchors.leftMargin: 8; y: 89; width: 72.5; text: qsTr("Select…")
                onClicked: fixedFontPopup.open()
            }

            Check {
                anchors.left: parent.left; anchors.leftMargin: 19; y: 130
                text: qsTr("Use fixed-width font for plain text messages")
                checked: Prefs.fixedWidthPlain
                onToggled: Prefs.fixedWidthPlain = !Prefs.fixedWidthPlain
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 19; y: 162
                text: qsTr("Color quoted text")
                checked: Prefs.colorQuoted
                onToggled: Prefs.colorQuoted = !Prefs.colorQuoted
            }

            Popup {
                anchors.left: parent.left; anchors.leftMargin: 34; y: 190; width: 144
                items: fontsColorsPage.quotePalette
                current: Prefs.quoteColor1
                onChosen: (v) => Prefs.quoteColor1 = v
            }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 34; y: 222; width: 144
                items: fontsColorsPage.quotePalette
                current: Prefs.quoteColor2
                onChosen: (v) => Prefs.quoteColor2 = v
            }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 34; y: 254; width: 144
                items: fontsColorsPage.quotePalette
                current: Prefs.quoteColor3
                onChosen: (v) => Prefs.quoteColor3 = v
            }

            id: fontsColorsPage
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 190; y: 190
                width: 253; height: 88
                color: "transparent"
                border.width: 1
                border.color: settings.quoteRim
                Label13 {
                    anchors.left: parent.left; anchors.leftMargin: 6; y: 5
                    text: qsTr("Level One")
                    color: Prefs.colorQuoted ? fontsColorsPage.quoteHex(Prefs.quoteColor1) : settings.colors.label.primary
                }
                Label13 {
                    anchors.left: parent.left; anchors.leftMargin: 6; y: 31
                    text: qsTr("Level Two")
                    color: Prefs.colorQuoted ? fontsColorsPage.quoteHex(Prefs.quoteColor2) : settings.colors.label.primary
                }
                Label13 {
                    anchors.left: parent.left; anchors.leftMargin: 6; y: 57
                    text: qsTr("Level Three")
                    color: Prefs.colorQuoted ? fontsColorsPage.quoteHex(Prefs.quoteColor3) : settings.colors.label.primary
                }
            }

            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 10; y: 254
                helpTitle: qsTr("Fonts & Colors")
                helpBody: qsTr("Customize the fonts used for your mailbox list, message list, and message body, choose fixed-width fonts for plain-text mail, and colorize quoted replies by nesting level.")
            }
        }
    }

    // Tab 4: Viewing (543x412 pt Dark / 543x390 pt Light, measured from ViewerPreferences.nib)
    Component {
        id: viewing
        Item {
            readonly property real dShift: settings.dark ? 0 : -22
            implicitHeight: 412 + dShift

            Label13 { id: listPrevLbl; anchors.left: parent.left; anchors.leftMargin: 41; y: 20; text: qsTr("List preview:") }
            Popup {
                anchors.left: listPrevLbl.right; anchors.leftMargin: 8; y: 16; width: 95
                items: [
                    { text: qsTr("None"), value: "0" },
                    { text: qsTr("1 Line"), value: "1" },
                    { text: qsTr("2 Lines"), value: "2" },
                    { text: qsTr("3 Lines"), value: "3" },
                    { text: qsTr("4 Lines"), value: "4" },
                    { text: qsTr("5 Lines"), value: "5" },
                ]
                current: Prefs.listPreview
                onChosen: (v) => Prefs.listPreview = v
            }

            Label13 { id: moveDiscLbl; anchors.left: parent.left; anchors.leftMargin: 41; y: 54; text: qsTr("Move discarded messages into:") }
            Popup {
                anchors.left: moveDiscLbl.right; anchors.leftMargin: 8; y: 50; width: 95
                items: [
                    { text: qsTr("Trash"), value: "trash" },
                    { text: qsTr("Archive"), value: "archive" },
                ]
                current: Prefs.discardTarget
                onChosen: (v) => Prefs.discardTarget = v
            }

            Check {
                anchors.left: parent.left; anchors.leftMargin: 43; y: 82
                text: qsTr("Automatically view next message after discarding or archiving a message")
                checked: Prefs.autoViewNext
                onToggled: Prefs.autoViewNext = !Prefs.autoViewNext
            }

            Label13 { id: showHdrLbl; anchors.left: parent.left; anchors.leftMargin: 41; y: 122; text: qsTr("Show message headers:") }
            Popup {
                id: mailHdrPop
                objectName: "mailHeaderDetailPopup"
                anchors.left: showHdrLbl.right; anchors.leftMargin: 8; y: 118; width: 115
                items: [
                    { text: qsTr("None"), value: "none" },
                    { text: qsTr("Default"), value: "default" },
                    { text: qsTr("All"), value: "all" },
                    { text: qsTr("Custom…"), value: "custom" },
                ]
                current: Prefs.headerDetail
                onChosen: (v) => {
                    if (v === "custom")
                        settings.openMessageHeadersSheet();
                    else
                        Prefs.headerDetail = v;
                }
            }
            FlatButton {
                objectName: "mailEditHeadersBtn"
                visible: Prefs.headerDetail === "custom"
                anchors.left: mailHdrPop.right; anchors.leftMargin: 8; y: 118; width: 108
                text: qsTr("Edit Headers…")
                onClicked: settings.openMessageHeadersSheet()
            }

            Check {
                anchors.left: parent.left; anchors.leftMargin: 56; y: 150
                text: qsTr("Display unread messages with bold font")
                checked: Prefs.boldUnread
                onToggled: Prefs.boldUnread = !Prefs.boldUnread
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 56; y: 172
                text: qsTr("Use Smart Addresses")
                checked: Prefs.smartAddresses
                onToggled: Prefs.smartAddresses = !Prefs.smartAddresses
            }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 75; y: 188; text: qsTr("Turn this off to always display names and addresses.") }
            Check {
                visible: settings.dark
                anchors.left: parent.left; anchors.leftMargin: 56; y: 208
                text: qsTr("Use dark backgrounds for messages")
                checked: Prefs.darkMessageBackgrounds
                onToggled: Prefs.darkMessageBackgrounds = !Prefs.darkMessageBackgrounds
            }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 41; y: 236 + dShift; text: qsTr("View conversations:") }
            Check {
                id: highlightUngroupedChk
                anchors.left: parent.left; anchors.leftMargin: 56; y: 260 + dShift
                text: qsTr("Highlight messages with color when not grouped")
                checked: Prefs.highlightUngrouped
                onToggled: Prefs.highlightUngrouped = !Prefs.highlightUngrouped
            }
            // NSColorWell (53x28 rounded pill bezel with inner 47x22 swatch)
            Rectangle {
                anchors.left: highlightUngroupedChk.right; anchors.leftMargin: 10; y: 260 + dShift
                width: 53; height: 28; radius: 14
                color: settings.btnFace
                Rectangle {
                    x: 3; y: 3
                    width: 47; height: 22; radius: 11
                    color: Prefs.highlightColor
                }
            }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 73; y: 279 + dShift; text: qsTr("Use the View menu to group messages by conversation.") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 56; y: 301 + dShift
                text: qsTr("Include related messages")
                checked: Prefs.includeRelated
                onToggled: Prefs.includeRelated = !Prefs.includeRelated
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 56; y: 323 + dShift
                text: qsTr("Show most recent message at the top")
                checked: Prefs.mostRecentTop
                onToggled: Prefs.mostRecentTop = !Prefs.mostRecentTop
            }

            Label13 { id: markReadLbl; anchors.left: parent.left; anchors.leftMargin: 41; y: 355 + dShift; text: qsTr("Mark as Read Behavior:") }
            Popup {
                anchors.left: markReadLbl.right; anchors.leftMargin: 8; y: 351 + dShift; width: 127.5
                items: [
                    { text: qsTr("Default"), value: "default" },
                    { text: qsTr("Never Automatically"), value: "never" },
                ]
                current: Prefs.markAsRead
                onChosen: (v) => Prefs.markAsRead = v
            }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 41; y: 378 + dShift; text: qsTr("Visible messages are marked as read when opening a conversation.") }

            HelpCircle {
                anchors.right: parent.right; anchors.rightMargin: 20; y: 372 + dShift
                helpTitle: qsTr("Viewing Messages")
                helpBody: qsTr("Control message list preview length, conversation threading, contact photos, dark message backgrounds, and when visible messages are marked as read.")
            }
        }
    }

    // Tab 5: Composing (measured from ComposingPreferences.nib)
    Component {
        id: composing
        Item {
            implicitHeight: 574

            Label13 { anchors.left: parent.left; anchors.leftMargin: 38; y: 16; text: qsTr("Composing:") }
            Label13 { id: msgFmtLbl; anchors.left: parent.left; anchors.leftMargin: 72; y: 46; text: qsTr("Message format:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 187; y: 42; width: 163
                items: [
                    { text: qsTr("Rich Text"), value: "rich" },
                    { text: qsTr("Plain Text"), value: "plain" },
                ]
                current: Prefs.messageFormat
                onChosen: (v) => Prefs.messageFormat = v
            }
            Label13 { anchors.left: parent.left; anchors.leftMargin: 72; y: 80; text: qsTr("Check spelling:"); opacity: 0.45 }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 187; y: 76; width: 163
                items: [
                    { text: qsTr("As I Type"), value: "type" },
                    { text: qsTr("When I Click Send"), value: "send" },
                    { text: qsTr("Never"), value: "never" },
                ]
                current: "never"
                enabled: false // Unavailable: compose spell-checking is not implemented
            }
            Check {
                id: autoCopyChk
                anchors.left: parent.left; anchors.leftMargin: 75; y: 114
                text: qsTr("Automatically")
                checked: Prefs.autoCopySelf
                onToggled: Prefs.autoCopySelf = !Prefs.autoCopySelf
            }
            Popup {
                id: autoCopyPop
                anchors.left: autoCopyChk.right; anchors.leftMargin: 8; y: 110; width: 109
                items: [
                    { text: qsTr("Cc:"), value: "cc" },
                    { text: qsTr("Bcc:"), value: "bcc" },
                ]
                current: Prefs.autoCopyKind
                onChosen: (v) => Prefs.autoCopyKind = v
            }
            Label13 { anchors.left: autoCopyPop.right; anchors.leftMargin: 8; y: 114; text: qsTr("myself") }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 38; y: 164; text: qsTr("Addressing:") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 194
                text: qsTr("When sending to a group, show all member addresses")
                checked: false
                enabled: false // Unavailable: contact-group address expansion is not implemented
            }
            Check {
                id: markExtChk
                anchors.left: parent.left; anchors.leftMargin: 75; y: 224
                text: qsTr("Mark addresses not ending with")
                checked: Prefs.markExternalDomains
                onToggled: Prefs.markExternalDomains = !Prefs.markExternalDomains
            }
            Rectangle {
                anchors.left: markExtChk.right; anchors.leftMargin: 8; anchors.right: parent.right; anchors.rightMargin: 36; y: 220; height: 24; radius: 6
                color: settings.fieldBg
                border.width: 1
                border.color: (Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : settings.fieldRim
                TextInput {
                    id: domainsInput
                    anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
                    verticalAlignment: TextInput.AlignVCenter
                    text: Prefs.internalDomains
                    color: settings.colors.label.primary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: settings.colors.label.primary
                    selectByMouse: true
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                    onTextEdited: Prefs.internalDomains = text
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; domainsMenu.open(); }
                    }
                    Platform.Menu {
                        id: domainsMenu
                        onAboutToShow: settings.menusOpen++
                        onAboutToHide: settings.menusOpen = Math.max(0, settings.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: domainsInput.canUndo; onTriggered: { domainsInput.undo(); Prefs.internalDomains = domainsInput.text; } }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: domainsInput.canRedo; onTriggered: { domainsInput.redo(); Prefs.internalDomains = domainsInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: domainsInput.selectedText.length > 0; onTriggered: { domainsInput.cut(); Prefs.internalDomains = domainsInput.text; } }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: domainsInput.selectedText.length > 0; onTriggered: domainsInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: domainsInput.canPaste; onTriggered: { domainsInput.paste(); Prefs.internalDomains = domainsInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: domainsInput.text.length > 0; onTriggered: domainsInput.selectAll() }
                    }
                }
            }
            Label13 { id: sendFromLbl; anchors.left: parent.left; anchors.leftMargin: 73; y: 254; text: qsTr("Send new messages from:") }
            Popup {
                objectName: "mailSendFromPopup"
                anchors.left: sendFromLbl.right; anchors.leftMargin: 8; y: 250; width: 252.5
                items: {
                    const list = [{ text: qsTr("Automatically select best account"), value: "auto" }];
                    for (const a of (MailStore.accounts || [])) {
                        if (a && a.id)
                            list.push({ text: (a.name || a.email || a.id) + (a.email ? (" (" + a.email + ")") : ""), value: String(a.id) });
                    }
                    return list;
                }
                current: Prefs.sendFromAccount
                onChosen: (v) => Prefs.sendFromAccount = v
            }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 38; y: 304; text: qsTr("Responding:") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 334
                text: qsTr("Personalize Smart Replies")
                checked: false
                enabled: false // Unavailable: Smart Replies are not implemented
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 364
                text: qsTr("Use the same message format as the original message")
                checked: Prefs.sameFormatAsOriginal
                onToggled: Prefs.sameFormatAsOriginal = !Prefs.sameFormatAsOriginal
            }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 92; y: 384; text: qsTr("Respond using Rich or Plain Text") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 406
                text: qsTr("Quote the text of the original message")
                checked: Prefs.quoteOriginal
                onToggled: Prefs.quoteOriginal = !Prefs.quoteOriginal
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 432
                text: qsTr("Increase quote level")
                checked: Prefs.increaseQuoteLevel
                onToggled: Prefs.increaseQuoteLevel = !Prefs.increaseQuoteLevel
            }
            Label13 { anchors.left: parent.left; anchors.leftMargin: 72; y: 458; text: qsTr("When quoting text in replies or forwards:") }
            Radio {
                anchors.left: parent.left; anchors.leftMargin: 73; y: 482
                text: qsTr("Include all of the original message text")
                chosen: Prefs.quoteScope === "all"
                onPicked: Prefs.quoteScope = "all"
            }
            Radio {
                anchors.left: parent.left; anchors.leftMargin: 73; y: 506
                text: qsTr("Include selected text, if any; otherwise include all text")
                chosen: Prefs.quoteScope === "selected"
                onPicked: Prefs.quoteScope = "selected"
            }
            Label13 { id: undoDelayLbl; anchors.left: parent.left; anchors.leftMargin: 72; y: 538; text: qsTr("Undo send delay:") }
            Popup {
                anchors.left: undoDelayLbl.right; anchors.leftMargin: 8; y: 534; width: 132
                items: [
                    { text: qsTr("Off"), value: "0" },
                    { text: qsTr("10 Seconds"), value: "10" },
                    { text: qsTr("20 Seconds"), value: "20" },
                    { text: qsTr("30 Seconds"), value: "30" },
                ]
                current: String(Prefs.undoSendDelay)
                onChosen: (v) => Prefs.undoSendDelay = Number(v) || 0
            }
        }
    }

    Connections {
        target: MailStore
        function onAccountsChanged() {
            const pref = String(Prefs.sendFromAccount || "auto").trim();
            if (pref !== "" && pref !== "auto"
                && !(MailStore.accounts || []).some(a => a && String(a.id || "").trim() === pref)) {
                Prefs.sendFromAccount = "auto";
            }
        }
    }

    function openSmtpServerList() {
        const accs = MailStore.accounts || [];
        const sendFrom = String(Prefs.sendFromAccount || "auto");
        const defaultId = (sendFrom !== "auto" && accs.some(a => a && String(a.id) === sendFrom))
            ? sendFrom
            : (accs.length > 0 && accs[0] ? String(accs[0].id || "") : "");
        const list = accs.map(a => {
            // Single source of truth: C++ MailStore.splitSmtpHostPort (mail/src/smtp_url.h)
            const parts = MailStore.splitSmtpHostPort(String(a.smtpHost || ""), Number(a.smtpPort || 0), a.smtpUseTls !== false);
            const accLabel = String(a.name || a.email || "");
            const isDef = String(a.id || "") === defaultId;
            return {
                accountId: String(a.id || ""),
                description: String(a.name || a.email || "SMTP"),
                host: String(parts.host || ""),
                port: Number(parts.port || 465),
                portText: String(parts.port || 465),
                useTls: parts.useTls !== false,
                userName: String(a.email || ""),
                accountName: isDef ? (accLabel + " (Default)") : accLabel,
                dirty: false,
            };
        });
        smtpSheet.servers = list;
        smtpSheet.errorText = "";
        smtpSheet.selectRow(list.length > 0 ? 0 : -1);
        smtpDialogWin.show();
        smtpDialogWin.requestActivate();
    }

    function openMessageHeadersSheet() {
        let cur = [];
        try {
            const parsed = JSON.parse(String(Prefs.customHeadersJson || "[]"));
            if (Array.isArray(parsed))
                cur = parsed.slice();
        } catch (e) {}
        headersSheet.headers = cur;
        headersSheet.selectedIndex = cur.length > 0 ? 0 : -1;
        headersSheet.errorText = "";
        headersDialogWin.show();
        headersDialogWin.requestActivate();
    }

    Window {
        id: smtpDialogWin
        objectName: "mailSmtpDialogWin"
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        transientParent: settings
        modality: Qt.WindowModal
        flags: Qt.Dialog | Qt.FramelessWindowHint
        width: 471; height: 507
        minimumWidth: 471; maximumWidth: 471
        minimumHeight: 507; maximumHeight: 507
        color: "transparent"
        visible: false
        SmtpServerListSheet {
            id: smtpSheet
            objectName: "mailSmtpServerListSheet"
            anchors.fill: parent
            dark: settings.dark
            activeControls: true
            onHelpClicked: settings.showHelp(qsTr("SMTP Servers"), qsTr("Edit the outgoing SMTP host, port, and TLS/SSL encryption for each configured Mail account. TLS encryption is always required (--ssl-reqd): port 465 uses Implicit TLS and port 587 uses STARTTLS."))
            onCancelled: smtpDialogWin.close()
            onAccepted: {
                if (!smtpSheet.hasSelection) {
                    smtpDialogWin.close();
                    return;
                }
                smtpSheet.syncCurrentToServers();
                const allRows = smtpSheet.servers || [];
                // Validate ALL modified rows before saving any so partial bad input is rejected up front.
                const toSave = [];
                for (let i = 0; i < allRows.length; ++i) {
                    const row = allRows[i];
                    if (!row.dirty && i !== smtpSheet.selectedIndex)
                        continue;
                    const portNum = parseInt(String(row.portText !== undefined ? row.portText : row.port).trim(), 10);
                    if (!Number.isFinite(portNum) || portNum < 1 || portNum > 65535) {
                        smtpSheet.selectRow(i);
                        smtpSheet.errorText = qsTr("Port must be between 1 and 65535.");
                        return;
                    }
                    const norm = MailStore.splitSmtpHostPort(String(row.host || ""), portNum, row.useTls !== false);
                    toSave.push({ index: i, accountId: row.accountId, host: String(norm.host || ""), port: Number(norm.port || portNum), useTls: norm.useTls !== false });
                }
                for (let j = 0; j < toSave.length; ++j) {
                    const item = toSave[j];
                    const res = MailStore.updateAccountSmtp(item.accountId, item.host, item.port, item.useTls);
                    if (!res || !res.ok) {
                        smtpSheet.selectRow(item.index);
                        smtpSheet.errorText = (res && res.error) ? String(res.error) : qsTr("Couldn't save SMTP settings.");
                        return;
                    }
                }
                smtpDialogWin.close();
            }
        }
    }

    Window {
        id: headersDialogWin
        objectName: "mailHeadersDialogWin"
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        transientParent: settings
        modality: Qt.WindowModal
        flags: Qt.Dialog | Qt.FramelessWindowHint
        width: 346; height: 231
        minimumWidth: 346; maximumWidth: 346
        minimumHeight: 231; maximumHeight: 231
        color: "transparent"
        visible: false
        MessageHeadersSheet {
            id: headersSheet
            objectName: "mailMessageHeadersSheet"
            anchors.fill: parent
            dark: settings.dark
            onCancelled: headersDialogWin.close()
            onAccepted: (hdrList) => {
                Prefs.customHeadersJson = JSON.stringify(hdrList || []);
                Prefs.headerDetail = "custom";
                headersDialogWin.close();
            }
        }
    }
}
