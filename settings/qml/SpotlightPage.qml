import QtQuick
import Ambrosia
import Settings

// Spotlight, as macOS 26 System Settings lays it out, for our Search
// (Super+Space): header card, Show Related Content, Reset Quick Keys & Search
// History, Help Improve Search, Results from System (Apps, Files ⓘ, Folders),
// and Results from Apps (Calculator, System Settings).
Page {
    id: page

    readonly property var off: Preferences.all.searchOff ?? []
    readonly property bool relatedContent: Preferences.all.searchRelatedContent ?? true
    readonly property bool saveSearchHistory: Preferences.all.searchSaveHistory !== undefined
        ? Preferences.all.searchSaveHistory
        : (Preferences.all.searchImprove !== false)
    readonly property bool clipboardSearch: Preferences.all.searchClipboard ?? false
    readonly property string clipboardDuration: Preferences.all.searchClipboardDuration ?? "8h"

    function showPrivacyHelp() {
        page.settings.showHelp(
            qsTr("About Search & Privacy"),
            qsTr("Spotlight searches your apps, files, folders, Contacts, Mail, Music, Calendar events, Reminders, Notes, System Settings, calculations, and unit conversions locally on this computer. Optional web searches and live currency lookups only run when you explicitly invoke them.")
        );
    }

    function allow(kind, on) {
        Preferences.set("searchOff", on ? off.filter(each => each !== kind) : off.concat([kind]));
    }

    Box {
        Item {
            width: parent.width
            height: 79.5
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                glyph: "spotlight"
                tint: "blue"
                size: 26
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 46
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 10.5
                spacing: 2
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Spotlight")
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Spotlight helps you quickly find things on your computer and shows suggestions from the Internet, Music, App Store, movie showtimes, locations nearby, and more.")
                }
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 70.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10.5
                text: qsTr("Show Related Content")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 9
                checked: page.relatedContent
                onToggled: Preferences.set("searchRelatedContent", !page.relatedContent)
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 31.5
                width: parent.width - 2 * Look.boxPadding
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                textFormat: Text.RichText
                linkColor: Look.dark ? "#429cff" : "#0068da"
                text: qsTr("Allow content from partners to be shown when searching or when looking up text or objects and photos.")
                    + " <a href='privacy' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#0068da") + ";'>" + qsTr("About Search & Privacy…") + "</a>"
                onLinkActivated: page.showPrivacyHelp()
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 51.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 11
                text: qsTr("Reset Quick Keys")
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 28
                anchors.right: resetKeysBtn.left
                anchors.rightMargin: 12
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Restore Spotlight Quick Keys to their default settings.")
            }
            PushButton {
                id: resetKeysBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reset Quick Keys…")
                onClicked: confirmSheet.ask("keys", qsTr("Reset Spotlight Quick Keys?"), qsTr("This restores all custom Spotlight Quick Keys to their default settings."), qsTr("Reset"))
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Save Recent Searches")
            }
            Switch {
                objectName: "spotlightSaveHistorySwitch"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: page.saveSearchHistory
                onToggled: Preferences.set("searchSaveHistory", !page.saveSearchHistory)
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spotlight Search History")
            }
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Delete Search History…")
                onClicked: confirmSheet.ask("history", qsTr("Delete Spotlight Search History?"), qsTr("All recent Spotlight searches stored on this computer will be permanently cleared."), qsTr("Delete"))
            }
        }
    }

    Box {
        Item {
            objectName: "spotlightImproveSearchRow"
            width: parent.width
            height: 32.5
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Help Improve Search")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 86
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 7
                width: parent.width - 2 * Look.boxPadding
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 13.5
                textFormat: Text.RichText
                linkColor: Look.dark ? "#429cff" : "#0068da"
                text: qsTr("Help improve Search by allowing local search ranking to learn from your Spotlight and Lookup queries. The information stays private and is used to improve search results.<br>Searches include general knowledge queries and requests to do things like play music and get directions.")
                    + " <a href='privacy' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#0068da") + ";'>" + qsTr("About Search & Privacy…") + "</a>"
                onLinkActivated: page.showPrivacyHelp()
            }
        }
    }

    Box {
        Item {
            readonly property real dividerInset: 0
            readonly property real dividerEndInset: 0
            width: parent.width
            height: 51.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 11
                text: qsTr("Results from System")
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 28
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Allows items and their content to appear in Spotlight.")
            }
        }
        Repeater {
            model: [
                { kind: "apps", name: qsTr("Apps") },
                { kind: "files", name: qsTr("Files") },
                { kind: "folders", name: qsTr("Folders") },
                { kind: "phoneApps", name: qsTr("Phone Apps") },
                { kind: "menuItems", name: qsTr("Menu Items") },
            ]
            FormRow {
                id: kind
                required property var modelData
                height: 35
                contentOffset: 0.5
                label: modelData.name
                Row {
                    spacing: 7
                    // Files' ⓘ: which kinds of file.
                    InfoButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: kind.modelData.kind === "files"
                        onClicked: fileKinds.open = true
                    }
                    Switch {
                        anchors.verticalCenter: parent.verticalCenter
                        checked: !page.off.includes(kind.modelData.kind)
                        onToggled: page.allow(kind.modelData.kind, !checked)
                    }
                }
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 65.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10.5
                text: qsTr("Results from Clipboard")
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 29
                anchors.right: clipboardSwitch.left
                anchors.rightMargin: 12
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("Allow Spotlight to search and display items you\u2019ve copied to your clipboard. Personal and sensitive information may appear in search results.")
            }
            Switch {
                id: clipboardSwitch
                objectName: "spotlightClipboardSwitch"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 25.5
                checked: page.clipboardSearch
                onToggled: Preferences.set("searchClipboard", !page.clipboardSearch)
            }
        }
        Item {
            width: parent.width
            height: 41
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clipboard history is available in Spotlight")
            }
            PopUpButton {
                objectName: "spotlightClipboardDurationPop"
                enabled: page.clipboardSearch
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("30 minutes"), value: "30m" },
                    { text: qsTr("8 hours"), value: "8h" },
                    { text: qsTr("7 days"), value: "7d" },
                ]
                current: page.clipboardDuration
                onChosen: (value) => Preferences.set("searchClipboardDuration", value)
            }
        }
        Item {
            width: parent.width
            height: 44.5
            PushButton {
                objectName: "spotlightClearClipboardBtn"
                enabled: page.clipboardSearch
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clear Clipboard History")
                onClicked: confirmSheet.ask("clipboard", qsTr("Clear Clipboard History?"), qsTr("All recent clipboard entries stored for Spotlight search will be cleared."), qsTr("Clear"))
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 35.5
        Row {
            anchors.right: parent.right
            y: 11.5
            spacing: 10
            PushButton {
                objectName: "spotlightPrivacyBtn"
                onWindow: true
                text: qsTr("Search Privacy\u2026")
                onClicked: {
                    privacyPathInput.text = "";
                    privacySheet.errorText = "";
                    privacyListPane.selectedIndex = -1;
                    privacySheet.open = true;
                    privacyPathInput.forceActiveFocus();
                }
            }
            HelpButton {
                topic: "spotlight"
            }
        }
    }

    SpotlightFilesSheet {
        id: fileKinds
        settings: page.settings
        off: page.off
        onAllow: (kind, on) => page.allow(kind, on)
    }

    Sheet {
        id: privacySheet
        objectName: "spotlightPrivacySheet"
        settings: page.settings
        sheetWidth: 380
        below: 16
        property string errorText: ""
        readonly property var excluded: Preferences.all.searchExcludedPaths ?? []
        function addPath(raw) {
            errorText = "";
            const check = Preferences.validatePrivacyFolder(String(raw || ""));
            if (!check || !check.ok) {
                errorText = (check && check.error) ? check.error : qsTr("Choose an existing folder.");
                privacyPathInput.forceActiveFocus();
                return false;
            }
            const p = String(check.path || "");
            if (p === "") {
                errorText = qsTr("Choose an existing folder.");
                privacyPathInput.forceActiveFocus();
                return false;
            }
            if (!excluded.includes(p))
                Preferences.set("searchExcludedPaths", excluded.concat([p]));
            privacyPathInput.text = "";
            privacyPathInput.forceActiveFocus();
            return true;
        }
        function removeSelected() {
            const idx = privacyListPane.selectedIndex;
            if (idx < 0 || idx >= excluded.length)
                return;
            const next = excluded.filter((_, i) => i !== idx);
            privacyListPane.selectedIndex = -1;
            errorText = "";
            Preferences.set("searchExcludedPaths", next);
        }
        Connections {
            target: Preferences
            function onSearchPrivacyFolderPicked(path) {
                if (privacySheet.open)
                    privacySheet.addPath(path);
            }
        }
        onAccepted: {
            if (privacyPathInput.text.trim() !== "")
                addPath(privacyPathInput.text);
            else
                close();
        }
        Label {
            width: parent.width
            font.weight: 600
            text: qsTr("Search Privacy")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("Prevent Spotlight from searching these folders:")
        }
        SpotlightPrivacyEmptyListPane {
            id: privacyListPane
            objectName: "spotlightPrivacyListPane"
            width: parent.width
            height: 170
            embedded: true
            dark: Look.dark
            locations: privacySheet.excluded
        }
        Label {
            objectName: "spotlightPrivacyError"
            visible: privacySheet.errorText !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: privacySheet.errorText
        }
        Row {
            width: parent.width
            spacing: 6
            NameField {
                id: privacyPathInput
                objectName: "spotlightPrivacyInput"
                width: parent.width - addExBtn.width - remExBtn.width - 12
                placeholder: qsTr("~/Private or click + to choose a folder")
            }
            PushButton {
                id: addExBtn
                objectName: "spotlightPrivacyAddBtn"
                text: "+"
                minimumWidth: 28
                onClicked: {
                    if (privacyPathInput.text.trim() !== "")
                        privacySheet.addPath(privacyPathInput.text);
                    else
                        Preferences.pickSearchPrivacyFolder();
                }
            }
            PushButton {
                id: remExBtn
                objectName: "spotlightPrivacyRemoveBtn"
                text: "−"
                minimumWidth: 28
                enabled: privacyListPane.selectedIndex >= 0 && privacyListPane.selectedIndex < privacySheet.excluded.length
                onClicked: privacySheet.removeSelected()
            }
        }
        trailing: [
            PushButton {
                objectName: "spotlightPrivacyDoneBtn"
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: privacySheet.close()
            }
        ]
    }

    Sheet {
        id: confirmSheet
        objectName: "spotlightConfirmSheet"
        settings: page.settings
        sheetWidth: 380
        property string actionKind: ""
        property string titleText: ""
        property string bodyText: ""
        property string acceptText: qsTr("OK")
        function ask(k, title, body, accept) {
            actionKind = k;
            titleText = title;
            bodyText = body;
            acceptText = accept;
            open = true;
        }
        onAccepted: {
            if (actionKind === "keys") Preferences.set("searchQuickKeys", []);
            else if (actionKind === "history") Preferences.set("searchHistory", []);
            else if (actionKind === "clipboard") Preferences.set("searchClipboardClearedAt", Date.now());
            close();
        }
        Column {
            width: parent.width
            spacing: 6
            Label {
                width: parent.width
                text: confirmSheet.titleText
                font.weight: 600
                wrapMode: Text.WordWrap
            }
            Label {
                width: parent.width
                text: confirmSheet.bodyText
                style: Theme.text.caption
                color: Theme.color.label.secondary
                wrapMode: Text.WordWrap
            }
        }
        trailing: [
            PushButton {
                objectName: "spotlightConfirmCancelBtn"
                text: qsTr("Cancel")
                onClicked: confirmSheet.close()
            },
            PushButton {
                objectName: "spotlightConfirmAcceptBtn"
                text: confirmSheet.acceptText
                primary: true
                onClicked: confirmSheet.accepted()
            }
        ]
    }
}
