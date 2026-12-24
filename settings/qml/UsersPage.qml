import QtQuick
import Ambrosia
import Settings

// Users & Groups: everyone with an account here (AccountsService), each with
// a sheet for their picture, name and whether they administer the computer,
// and Add User…. Changing someone else asks for an administrator's password
// (polkit). Left out: the Guest User, groups, automatic login (SDDM's, which
// only root may change) and network account servers.
Page {
    id: page

    Component.onCompleted: Accounts.read()

    // The user whose sheet is open.
    property var shown: null
    readonly property var current: shown ? Accounts.users.find(user => user.path === shown.path) ?? shown : null
    property string shownGroupName: ""
    readonly property var currentGroup: shownGroupName !== "" ? (Accounts.groups.find(g => g.name === shownGroupName) ?? null) : null
    function nameOf(user) {
        return user.fullName !== "" ? user.fullName : user.name;
    }

    readonly property bool guestEnabled: Preferences.all.guestUserEnabled ?? false
    readonly property bool diskEncrypted: Privacy.diskEncryption === "on"
    readonly property string autoLoginUser: Accounts.autoLoginUser
    readonly property var autoLoginItems: {
        const list = [{ text: qsTr("Off"), value: "off" }];
        for (let i = 0; i < Accounts.users.length; i++) {
            const u = Accounts.users[i];
            list.push({ text: page.nameOf(u), value: u.name });
        }
        return list;
    }

    Box {
        Repeater {
            model: Accounts.users
            Item {
                id: row
                required property var modelData
                width: parent ? parent.width : Look.boxWidth
                height: 54
                UserPicture {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    source: row.modelData.icon
                }
                Column {
                    x: 50
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Label { text: page.nameOf(row.modelData) }
                    Label {
                        text: row.modelData.admin ? qsTr("Admin") : qsTr("Standard")
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
                InfoButton {
                    x: row.width - Look.boxPadding - width - 2
                    y: 11.5
                    onClicked: {
                        page.shown = row.modelData;
                        fullNameField.text = page.nameOf(row.modelData);
                        userSheet.open = true;
                    }
                }
            }
        }
        Item {
            width: parent ? parent.width : Look.boxWidth
            height: 54
            UserPicture {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                source: ""
            }
            Column {
                x: 50
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Label { text: qsTr("Guest User") }
                Label {
                    text: page.guestEnabled ? qsTr("On") : qsTr("Off")
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                }
            }
            InfoButton {
                x: parent.width - Look.boxPadding - width - 2
                y: 11.5
                onClicked: guestSheet.open = true
            }
        }
        Repeater {
            model: Accounts.groups
            Item {
                id: groupRow
                required property var modelData
                width: parent ? parent.width : Look.boxWidth
                height: 54
                PaneIcon {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    size: 28
                    glyph: "users"
                    tint: "gray"
                }
                Column {
                    x: 50
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Label { text: groupRow.modelData.name }
                    Label {
                        readonly property int mCount: (groupRow.modelData.members ?? []).length
                        text: mCount === 0 ? qsTr("Group") : qsTr("Group · %n member(s)", "", mCount)
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
                InfoButton {
                    x: groupRow.width - Look.boxPadding - width - 2
                    y: 11.5
                    onClicked: {
                        page.shownGroupName = groupRow.modelData.name;
                        groupInfoSheet.open = true;
                    }
                }
            }
        }
    }
    Item {
        width: Look.boxWidth
        height: 44
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 0
            spacing: 10
            PushButton {
                text: qsTr("Add Group…")
                onWindow: true
                onClicked: groupSheet.open = true
            }
            PushButton {
                text: qsTr("Add User…")
                onWindow: true
                onClicked: addSheet.show()
            }
        }
    }

    Box {
        FormRow {
            height: 52
            firstLine: Look.popupHeight
            label: qsTr("Automatically log in as")
            description: page.diskEncrypted
                ? qsTr("Automatic login can’t be turned on because disk encryption is enabled.")
                : qsTr("Automatically sign in to this account when this computer starts.")
            PopUpButton {
                enabled: !page.diskEncrypted && Accounts.users.length > 0
                items: page.autoLoginItems
                current: page.diskEncrypted ? "off" : page.autoLoginUser
                onChosen: (value) => Accounts.setAutoLogin(value)
            }
        }
        FormRow {
            height: 52
            firstLine: Look.popupHeight
            label: qsTr("Network account server")
            PushButton {
                text: qsTr("Edit…")
                onClicked: networkServerSheet.open = true
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 36
        HelpButton {
            anchors.right: parent.right
            y: 10
        }
    }

    Sheet {
        id: guestSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Allow guests to log in to this computer")
                Switch {
                    checked: page.guestEnabled
                    onToggled: Preferences.set("guestUserEnabled", !page.guestEnabled)
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: guestSheet.close()
            }
        ]
    }

    Sheet {
        id: groupSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        readonly property string problem: Accounts.groupNameProblem(newGroupField.text)
        readonly property bool canCreate: newGroupField.text.trim() !== "" && problem === ""
        onOpenChanged: if (open) newGroupField.text = ""
        onAccepted: {
            if (!canCreate)
                return;
            Accounts.createGroup(newGroupField.text.trim());
            close();
        }
        Label {
            text: qsTr("New Group")
            font.weight: 600
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Group name")
                NameField {
                    id: newGroupField
                    width: 220
                    placeholder: qsTr("lowercase, e.g. developers")
                    onCommitted: if (groupSheet.canCreate) groupSheet.accepted()
                }
            }
        }
        Label {
            visible: groupSheet.problem !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: groupSheet.problem
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: groupSheet.close()
            },
            PushButton {
                text: qsTr("Create Group")
                primary: true
                enabled: groupSheet.canCreate
                onClicked: groupSheet.accepted()
            }
        ]
    }

    Sheet {
        id: groupInfoSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Label {
            text: page.currentGroup?.name ?? page.shownGroupName
            font.weight: 600
        }
        Box {
            width: parent.width
            Repeater {
                model: Accounts.users
                FormRow {
                    id: memberRow
                    required property var modelData
                    readonly property bool isMember: (page.currentGroup?.members ?? []).includes(modelData.name)
                    label: page.nameOf(modelData)
                    Switch {
                        checked: memberRow.isMember
                        onToggled: Accounts.setGroupMember(page.shownGroupName, memberRow.modelData.name, !checked)
                    }
                }
            }
        }
        leading: [
            PushButton {
                text: qsTr("Delete Group")
                enabled: page.shownGroupName !== ""
                onClicked: {
                    Accounts.deleteGroup(page.shownGroupName);
                    page.shownGroupName = "";
                    groupInfoSheet.close();
                }
            }
        ]
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: groupInfoSheet.accepted()
            }
        ]
    }

    Sheet {
        id: networkServerSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Network account server")
                NameField {
                    width: 220
                    value: Preferences.all.networkAccountServer ?? ""
                    placeholder: qsTr("Not joined")
                    onCommitted: (text) => Preferences.set("networkAccountServer", text.trim())
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: networkServerSheet.close()
            }
        ]
    }

    // A user's sheet: picture, full name, admin; Delete User… for anyone but you.
    Sheet {
        id: userSheet
        settings: page.settings
        sheetWidth: 440
        below: 24
        onAccepted: {
            if (page.current && fullNameField.text.trim() !== "" && fullNameField.text !== page.nameOf(page.current))
                Accounts.setFullName(page.current.path, fullNameField.text);
            close();
        }
        // As the Mac's sheet: the picture on top, the name and password in
        // one box, who administers in the next, Cancel and OK.
        Item {
            width: parent.width
            height: 64
            UserPicture {
                anchors.centerIn: parent
                width: 64
                height: 64
                source: page.current?.icon ?? ""
                MouseArea {
                    anchors.fill: parent
                    onClicked: pictureSheet.open = true
                }
            }
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("User name")
                NameField {
                    id: fullNameField
                    width: 220
                    ring: false
                    activeFocusOnTab: true
                    Accessible.name: qsTr("User name")
                }
            }
            FormRow {
                visible: page.current?.me ?? false
                label: qsTr("Password")
                PushButton {
                    text: qsTr("Change…")
                    onClicked: {
                        userSheet.close();
                        page.settings.choose("password");
                    }
                }
            }
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Allow this user to administer this computer")
                Switch {
                    // You can't stop being the last administrator.
                    enabled: !(page.current?.me && page.current?.admin && Accounts.admins < 2)
                    opacity: enabled ? 1 : 0.5
                    checked: page.current?.admin ?? false
                    onToggled: Accounts.setAdmin(page.current.path, !checked)
                }
            }
        }
        leading: [
            PushButton {
                visible: !(page.current?.me ?? true)
                text: qsTr("Delete User…")
                onClicked: {
                    removeHome.checked = false;
                    deleteSheet.open = true;
                }
            }
        ]
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 70
                onClicked: userSheet.close()
            },
            PushButton {
                text: qsTr("OK")
                primary: true
                minimumWidth: 70
                onClicked: userSheet.accepted()
            }
        ]
    }

    // The system's pictures to choose from.
    Sheet {
        id: pictureSheet
        settings: page.settings
        sheetWidth: 440
        below: 24
        onAccepted: close()
        Label {
            text: qsTr("Choose a picture")
            font.weight: 600
        }
        Grid {
            columns: 6
            spacing: 12
            Repeater {
                model: Accounts.pictures
                Item {
                    required property string modelData
                    width: 52
                    height: 52
                    UserPicture {
                        anchors.fill: parent
                        source: parent.modelData
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: width / 2
                        color: "transparent"
                        border.width: 3
                        border.color: Look.accentBlue
                        visible: area.containsMouse
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            Accounts.setPicture(page.current.path, parent.modelData);
                            pictureSheet.close();
                        }
                    }
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: pictureSheet.close()
            }
        ]
    }

    Sheet {
        id: deleteSheet
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            Accounts.deleteUser(page.current.uid, removeHome.checked);
            close();
            userSheet.close();
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            font.weight: 600
            text: qsTr("Delete the user “%1”?").arg(page.current ? page.nameOf(page.current) : "")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.color.label.secondary
            text: qsTr("They won't be able to log in to this computer any more.")
        }
        CheckBox {
            id: removeHome
            text: qsTr("Delete their home folder too")
            onToggled: checked = !checked
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 88
                onClicked: deleteSheet.close()
            },
            PushButton {
                text: qsTr("Delete User")
                primary: true
                minimumWidth: 88
                onClicked: deleteSheet.accepted()
            }
        ]
    }

    Sheet {
        id: addSheet
        settings: page.settings
        sheetWidth: 460
        below: 24

        property string problem: ""
        property bool adding: false
        // The account name follows the full name until it's typed in.
        property bool nameTyped: false
        readonly property string nameProblem: Accounts.nameProblem(nameField.text)
        readonly property bool ready: fullField.text.trim() !== "" && nameField.text !== "" && nameProblem === ""
            && passwordField.text !== "" && passwordField.text === verifyNew.text && !adding
        function show() {
            fullField.text = "";
            nameField.text = "";
            passwordField.text = "";
            verifyNew.text = "";
            adminNew.checked = false;
            nameTyped = false;
            problem = "";
            open = true;
            fullField.forceActiveFocus();
        }
        onOpenChanged: {
            if (!open) {
                passwordField.text = "";
                verifyNew.text = "";
            }
        }
        onAccepted: {
            if (!ready)
                return;
            adding = true;
            problem = "";
            Accounts.createUser(fullField.text.trim(), nameField.text, passwordField.text, adminNew.checked);
        }
        Connections {
            target: Accounts
            function onCreateDone(ok, message) {
                addSheet.adding = false;
                if (ok)
                    addSheet.close();
                else
                    addSheet.problem = message;
            }
        }

        Label {
            text: qsTr("New User")
            font.weight: 600
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Full name")
                NameField {
                    id: fullField
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    Accessible.name: qsTr("Full name")
                    onTextChanged: if (!addSheet.nameTyped) nameField.text = Accounts.suggestName(text)
                }
            }
            FormRow {
                label: qsTr("Account name")
                description: addSheet.nameProblem !== "" ? addSheet.nameProblem : qsTr("This will be the name of the home folder.")
                NameField {
                    id: nameField
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    Accessible.name: qsTr("Account name")
                    onTextEdited: addSheet.nameTyped = true
                }
            }
            FormRow {
                label: qsTr("Password")
                NameField {
                    id: passwordField
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    passwordCharacter: "•"
                    Accessible.name: qsTr("Password")
                }
            }
            FormRow {
                label: qsTr("Verify")
                NameField {
                    id: verifyNew
                    width: 240
                    ring: false
                    activeFocusOnTab: true
                    echoMode: TextInput.Password
                    Accessible.passwordEdit: true
                    passwordCharacter: "•"
                    Accessible.name: qsTr("Verify")
                }
            }
            FormRow {
                label: qsTr("Allow this user to administer this computer")
                Switch {
                    id: adminNew
                    onToggled: checked = !checked
                }
            }
        }
        Label {
            width: parent.width
            visible: addSheet.problem !== "" || (verifyNew.text !== "" && verifyNew.text !== passwordField.text)
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: addSheet.problem !== "" ? addSheet.problem : qsTr("The passwords don't match.")
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                enabled: !addSheet.adding
                onClicked: addSheet.close()
            },
            PushButton {
                text: qsTr("Create User")
                primary: true
                enabled: addSheet.ready
                onClicked: addSheet.accepted()
            }
        ]
    }
}
