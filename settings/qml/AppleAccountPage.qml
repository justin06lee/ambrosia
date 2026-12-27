import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Settings

// Apple Account & iCloud settings page, modeled after macOS 26 System Settings:
// centered circular avatar, name, Apple ID email, Tier 1 (App-Specific Password
// for Mail, CalDAV Calendar, CardDAV Contacts) & Tier 2 (iCloud Web + 6-digit
// 2FA for Drive, Photos, Notes, Reminders) sign-in sheets, and Saved to iCloud
// toggles with live synced counts.
Page {
    id: page

    property string statusBanner: ""
    property bool statusError: false

    function serviceOn(name) {
        return AppleAccount.services[name] !== false;
    }

    function partialServices() {
        const p = AppleAccount.partial || ({});
        const names = [];
        if (p.drive) names.push(qsTr("iCloud Drive"));
        if (p.photos) names.push(qsTr("Photos"));
        if (p.notes) names.push(qsTr("Notes"));
        return names;
    }

    function countNote(name) {
        const c = AppleAccount.counts;
        const part = (AppleAccount.partial && AppleAccount.partial[name]) ? qsTr(" · partial list") : "";
        if (name === "calendar") {
            const cals = c.calendars ?? 0;
            const evs = c.events ?? 0;
            return cals > 0 ? qsTr("%1 calendars · %2 events").arg(cals).arg(evs) : qsTr("2-way CalDAV sync");
        }
        if (name === "contacts") {
            const n = c.contacts ?? 0;
            return n > 0 ? qsTr("%1 contacts synced").arg(n) : qsTr("CardDAV sync & Mail autocomplete");
        }
        if (name === "mail")
            return AppleAccount.hasAppPassword ? qsTr("Configured in Ambrosia Mail") : qsTr("IMAP / SMTP via App-Specific Password");
        if (name === "drive") {
            const n = c.driveFiles ?? 0;
            return (n > 0 ? qsTr("%1 files in ~/iCloud Drive (download-only)").arg(n) : qsTr("Downloads to ~/iCloud Drive (local changes stay on this computer)")) + part;
        }
        if (name === "photos") {
            const n = c.photos ?? 0;
            return (n > 0 ? qsTr("%1 photos in ~/Pictures/iCloud Photos (download-only)").arg(n) : qsTr("Downloads to ~/Pictures/iCloud Photos (download-only)")) + part;
        }
        if (name === "notes") {
            const n = c.notes ?? 0;
            return (n > 0 ? qsTr("%1 notes downloaded (download-only)").arg(n) : qsTr("Downloads iCloud notes into Ambrosia Notes (download-only)")) + part;
        }
        if (name === "reminders") {
            const n = c.reminders ?? 0;
            return n > 0 ? qsTr("%1 reminders downloaded (download-only)").arg(n) : qsTr("Downloads iCloud reminders into Ambrosia Reminders (download-only)");
        }
        return qsTr("Sign in inside Ambrosia Music");
    }

    Connections {
        target: AppleAccount
        function onTwoFactorNeeded() {
            webSheet.open = false;
            twoFactorCode.text = "";
            twoFactorSheet.open = true;
        }
        function onAuthFinished(ok, message) {
            appSheet.open = false;
            webSheet.open = false;
            twoFactorSheet.open = false;
            page.statusError = !ok;
            page.statusBanner = ok ? qsTr("Apple Account connected. Syncing iCloud data…") : message;
        }
    }

    // Centered macOS 26 Apple Account profile header
    Item {
        width: Look.boxWidth
        height: 154

        Column {
            anchors.centerIn: parent
            spacing: 6

            // Circular avatar
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 68
                height: 68
                radius: 34
                gradient: Gradient {
                    GradientStop { position: 0.0; color: AppleAccount.signedIn ? "#5aa9ff" : (Look.dark ? "#4b4c50" : "#c6c8ce") }
                    GradientStop { position: 1.0; color: AppleAccount.signedIn ? "#0a60ff" : (Look.dark ? "#35363a" : "#a3a6ae") }
                }
                border.width: 1
                border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.08)

                Text {
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: AppleAccount.signedIn ? (AppleAccount.initials || "A") : ""
                    font.family: Theme.uiFont
                    font.pixelSize: AppleAccount.signedIn ? 26 : 30
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                }
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: AppleAccount.signedIn ? (AppleAccount.displayName || AppleAccount.appleId) : qsTr("Apple Account")
                style: Theme.text.title2
                font.weight: Font.Bold
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: AppleAccount.signedIn ? AppleAccount.appleId : qsTr("Sign in to sync Mail, Calendar, Contacts, Drive, Photos & more")
                style: Theme.text.body
                color: Theme.color.label.secondary
            }
        }
    }

    // Status or error notice
    Box {
        visible: page.statusBanner !== "" || AppleAccount.lastError !== "" || AppleAccount.adpBlocked || page.partialServices().length > 0
        FormRow {
            label: AppleAccount.adpBlocked
                ? qsTr("Advanced Data Protection")
                : (page.statusError || AppleAccount.lastError !== "" || page.partialServices().length > 0) ? qsTr("Sync Notice") : qsTr("Status")
            description: AppleAccount.adpBlocked
                ? AppleAccount.webAuthStatus
                : (AppleAccount.lastError !== ""
                    ? AppleAccount.lastError
                    : (page.partialServices().length > 0
                        ? qsTr("Partial sync for %1 — some items could not be fetched from iCloud.").arg(page.partialServices().join(", "))
                        : page.statusBanner))
        }
    }

    // Account Connections (Tier 1 Official Protocols + Tier 2 iCloud Web 2FA)
    SectionHeading { first: true; text: qsTr("Sign-In & Connections") }
    Box {
        FormRow {
            label: qsTr("Mail, Calendar & Contacts")
            description: AppleAccount.hasAppPassword
                ? qsTr("Connected via official IMAP, CalDAV & CardDAV")
                : qsTr("Uses an Apple App-Specific Password (recommended)")
            PushButton {
                text: AppleAccount.hasAppPassword ? qsTr("Update…") : qsTr("Sign In…")
                primary: !AppleAccount.hasAppPassword
                enabled: !AppleAccount.busy
                onClicked: {
                    appAppleId.text = AppleAccount.appleId;
                    appDisplayName.text = AppleAccount.displayName;
                    appPasswordField.text = "";
                    appSheet.open = true;
                }
            }
        }
        FormRow {
            label: qsTr("iCloud Web (Drive, Photos, Notes, Reminders)")
            description: AppleAccount.hasWebSession
                ? (AppleAccount.webAuthStatus || qsTr("Connected with trusted 2FA session"))
                : qsTr("Signs in with Apple ID + 6-digit verification code")
            PushButton {
                text: AppleAccount.hasWebSession ? qsTr("Re-verify…") : qsTr("Connect…")
                primary: AppleAccount.hasAppPassword && !AppleAccount.hasWebSession
                enabled: !AppleAccount.busy
                onClicked: {
                    webAppleId.text = AppleAccount.appleId;
                    webPasswordField.text = "";
                    webSheet.open = true;
                }
            }
        }
    }

    // Saved to iCloud toggles
    SectionHeading { text: qsTr("Saved to iCloud") }
    Box {
        Repeater {
            model: [
                { id: "drive", name: qsTr("iCloud Drive"), glyph: "storage", tint: "blue" },
                { id: "photos", name: qsTr("Photos"), glyph: "wallpaper", tint: "pink" },
                { id: "mail", name: qsTr("Mail"), glyph: "notifications", tint: "blue" },
                { id: "calendar", name: qsTr("Calendars"), glyph: "datetime", tint: "red" },
                { id: "contacts", name: qsTr("Contacts"), glyph: "users", tint: "gray" },
                { id: "reminders", name: qsTr("Reminders"), glyph: "loginitems", tint: "blue" },
                { id: "notes", name: qsTr("Notes"), glyph: "general", tint: "orange" },
                { id: "music", name: qsTr("Apple Music"), glyph: "sound", tint: "pink" },
            ]
            FormRow {
                required property var modelData
                label: modelData.name
                description: page.countNote(modelData.id)
                Switch {
                    checked: page.serviceOn(modelData.id)
                    enabled: !AppleAccount.busy
                    onToggled: AppleAccount.setService(modelData.id, !checked)
                }
            }
        }
    }

    // Sync & Sign Out controls (also shown when state file is corrupt so the user has a safe way out)
    Box {
        visible: AppleAccount.signedIn || AppleAccount.stateCorrupt
        FormRow {
            visible: AppleAccount.signedIn
            label: qsTr("iCloud Sync")
            description: AppleAccount.busy ? qsTr("Syncing with iCloud…") : qsTr("Automatically syncs every 5 minutes in the background")
            Row {
                spacing: 8
                Spinner {
                    anchors.verticalCenter: parent.verticalCenter
                    running: AppleAccount.busy
                    visible: AppleAccount.busy
                }
                PushButton {
                    text: qsTr("Sync Now")
                    enabled: !AppleAccount.busy
                    onClicked: AppleAccount.syncNow()
                }
            }
        }
        FormRow {
            label: AppleAccount.stateCorrupt ? qsTr("Reset Apple Account State") : qsTr("Sign Out of Apple Account")
            description: AppleAccount.stateCorrupt
                ? qsTr("Backs up the corrupt state file and clears saved iCloud credentials; keeps all local files")
                : qsTr("Clears saved credentials from your keyring; keeps local files")
            PushButton {
                text: AppleAccount.stateCorrupt ? qsTr("Sign Out & Reset…") : qsTr("Sign Out…")
                enabled: !AppleAccount.busy
                onClicked: AppleAccount.signOut()
            }
        }
    }

    // Sheet 1: Tier 1 App-Specific Password Sign-In
    Sheet {
        id: appSheet
        settings: page.settings
        sheetWidth: 440
        onOpenChanged: if (!open) appPasswordField.text = ""
        onAccepted: {
            if (appAppleId.text.trim() !== "" && appPasswordField.text.trim() !== "")
                AppleAccount.loginApp(appAppleId.text, appDisplayName.text, appPasswordField.text);
        }

        Label {
            text: qsTr("Sign in with App-Specific Password")
            style: Theme.text.headline
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            text: qsTr("Connects iCloud Mail, 2-way CalDAV Calendars, and CardDAV Contacts using Apple's official protocols. Generate a password at account.apple.com ▸ Sign-In and Security ▸ App-Specific Passwords.")
            style: Theme.text.caption
            color: Theme.color.label.secondary
        }
        Box {
            FormRow {
                label: qsTr("Apple ID")
                NameField {
                    id: appAppleId
                    width: 220
                    ring: false
                    placeholder: "name@icloud.com"
                }
            }
            FormRow {
                label: qsTr("Full Name")
                NameField {
                    id: appDisplayName
                    width: 220
                    ring: false
                    placeholder: qsTr("Full Name")
                }
            }
            FormRow {
                label: qsTr("App-Specific Password")
                NameField {
                    id: appPasswordField
                    width: 220
                    ring: false
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    placeholder: "xxxx-xxxx-xxxx-xxxx"
                }
            }
        }

        leading: PushButton {
            text: qsTr("Open account.apple.com…")
            onClicked: AppleAccount.openUrl("https://account.apple.com/account/manage/section/security")
        }
        trailing: [
            PushButton { text: qsTr("Cancel"); onClicked: appSheet.close() },
            PushButton {
                text: qsTr("Sign In")
                primary: true
                enabled: appAppleId.text.trim() !== "" && appPasswordField.text.trim() !== "" && !AppleAccount.busy
                onClicked: AppleAccount.loginApp(appAppleId.text, appDisplayName.text, appPasswordField.text)
            }
        ]
    }

    // Sheet 2: Tier 2 iCloud Web Sign-In
    Sheet {
        id: webSheet
        settings: page.settings
        sheetWidth: 420
        onOpenChanged: if (!open) webPasswordField.text = ""
        onAccepted: {
            if (webAppleId.text.trim() !== "" && webPasswordField.text !== "")
                AppleAccount.loginWeb(webAppleId.text, webPasswordField.text);
        }

        Label {
            text: qsTr("Connect iCloud Web Session")
            style: Theme.text.headline
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            text: qsTr("Sign in with your Apple Account for download-only sync of iCloud Drive, iCloud Photos, Notes, and Reminders. Local edits and deletions stay on this computer and are not uploaded to Apple. Apple will send a 6-digit verification code to your trusted devices.")
            style: Theme.text.caption
            color: Theme.color.label.secondary
        }
        Box {
            FormRow {
                label: qsTr("Apple ID")
                NameField {
                    id: webAppleId
                    width: 210
                    ring: false
                    placeholder: "name@icloud.com"
                }
            }
            FormRow {
                label: qsTr("Password")
                NameField {
                    id: webPasswordField
                    width: 210
                    ring: false
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    placeholder: qsTr("Apple Account Password")
                }
            }
        }

        trailing: [
            PushButton { text: qsTr("Cancel"); onClicked: webSheet.close() },
            PushButton {
                text: qsTr("Continue")
                primary: true
                enabled: webAppleId.text.trim() !== "" && webPasswordField.text !== "" && !AppleAccount.busy
                onClicked: AppleAccount.loginWeb(webAppleId.text, webPasswordField.text)
            }
        ]
    }

    // Sheet 3: Native macOS 6-Digit Two-Factor Authentication Code Sheet
    Sheet {
        id: twoFactorSheet
        settings: page.settings
        sheetWidth: 400
        onOpenChanged: { twoFactorCode.text = ""; if (open) twoFactorCode.forceActiveFocus(); }
        onAccepted: {
            if (twoFactorCode.text.trim().length === 6)
                AppleAccount.verifyTwoFactor(twoFactorCode.text.trim());
        }

        Label {
            text: qsTr("Apple Account Verification Code")
            style: Theme.text.headline
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            text: qsTr("A message with a verification code has been sent to your Apple devices. Enter the 6-digit code to continue.")
            style: Theme.text.caption
            color: Theme.color.label.secondary
        }

        Item {
            width: parent.width
            height: 58

            // Hidden real input capturing keyboard + paste cleanly, rendered as 6 macOS boxes
            TextInput {
                id: twoFactorCode
                anchors.fill: parent
                opacity: 0
                activeFocusOnTab: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Six-digit verification code")
                maximumLength: 6
                inputMethodHints: Qt.ImhDigitsOnly
                validator: RegularExpressionValidator { regularExpression: /[0-9]{0,6}/ }
                onTextChanged: {
                    if (text.length === 6 && !AppleAccount.busy)
                        AppleAccount.verifyTwoFactor(text);
                }
            }

            Row {
                anchors.centerIn: parent
                spacing: 8
                Repeater {
                    model: 6
                    Rectangle {
                        required property int index
                        readonly property bool focusedCell: twoFactorCode.activeFocus && twoFactorCode.text.length === index
                        width: 40
                        height: 46
                        radius: 8
                        color: Look.dark ? "#181818" : "#ffffff"
                        border.width: 1
                        border.color: focusedCell ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#313030" : "#eeeeee"))

                        Rectangle {
                            visible: parent.focusedCell
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: parent.radius + 3
                            color: "transparent"
                            border.width: 3
                            border.color: Look.focusRing
                        }

                        Text {
                            anchors.centerIn: parent
                            text: twoFactorCode.text.length > index ? twoFactorCode.text.charAt(index) : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            color: Theme.color.label.primary
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    twoFactorCode.forceActiveFocus();
                    if (mouse.button === Qt.RightButton)
                        twoFactorMenu.open();
                }
            }
            Platform.Menu {
                id: twoFactorMenu
                onAboutToShow: page.settings.menusOpen += 1
                onAboutToHide: page.settings.menusOpen = Math.max(0, page.settings.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Paste"); enabled: twoFactorCode.canPaste; onTriggered: twoFactorCode.paste() }
                Platform.MenuItem { text: qsTr("Clear"); enabled: twoFactorCode.text.length > 0; onTriggered: twoFactorCode.text = "" }
            }
        }

        trailing: [
            PushButton { text: qsTr("Cancel"); onClicked: twoFactorSheet.close() },
            PushButton {
                text: qsTr("Verify")
                primary: true
                enabled: twoFactorCode.text.length === 6 && !AppleAccount.busy
                onClicked: AppleAccount.verifyTwoFactor(twoFactorCode.text)
            }
        ]
    }
}
