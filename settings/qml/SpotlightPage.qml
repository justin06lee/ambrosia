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
    readonly property bool improveSearch: Preferences.all.searchImprove ?? true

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
                x: Look.boxPadding
                y: Look.boxPadding
                glyph: "spotlight"
                tint: "blue"
                size: 28
            }
            Column {
                x: 48
                y: Look.boxPadding
                width: parent.width - x - Look.boxPadding
                spacing: 2
                Label {
                    text: qsTr("Spotlight")
                    font.weight: 600
                }
                Label {
                    width: parent.width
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
                x: Look.boxPadding
                y: 12
                text: qsTr("Show Related Content")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                y: 10
                checked: page.relatedContent
                onToggled: Preferences.set("searchRelatedContent", !page.relatedContent)
            }
            Label {
                x: Look.boxPadding
                y: 33
                width: parent.width - 2 * Look.boxPadding
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                textFormat: Text.RichText
                linkColor: Look.dark ? "#429cff" : "#007aff"
                text: qsTr("Allow content from partners to be shown when searching or when looking up text or objects and photos.")
                    + " <a href='privacy' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("About Search & Privacy…") + "</a>"
                onLinkActivated: page.showPrivacyHelp()
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 51.5
            Label {
                x: Look.boxPadding
                y: 11
                text: qsTr("Reset Quick Keys")
            }
            Label {
                x: Look.boxPadding
                y: 28
                width: resetKeysBtn.x - x - 12
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Restore Spotlight Quick Keys to their default settings.")
            }
            PushButton {
                id: resetKeysBtn
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reset Quick Keys…")
                onClicked: confirmSheet.ask("keys", qsTr("Reset Spotlight Quick Keys?"), qsTr("This restores all custom Spotlight Quick Keys to their default settings."), qsTr("Reset"))
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spotlight Search History")
            }
            PushButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Delete Search History…")
                onClicked: confirmSheet.ask("history", qsTr("Delete Spotlight Search History?"), qsTr("All recent Spotlight searches stored on this computer will be permanently cleared."), qsTr("Delete"))
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 32.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Help Improve Search")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: page.improveSearch
                onToggled: Preferences.set("searchImprove", !page.improveSearch)
            }
        }
        Item {
            width: parent.width
            height: 86
            Label {
                x: Look.boxPadding
                y: 10
                width: parent.width - 2 * Look.boxPadding
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 13.5
                textFormat: Text.RichText
                linkColor: Look.dark ? "#429cff" : "#007aff"
                text: qsTr("Help improve Search by allowing local search ranking to learn from your Spotlight and Lookup queries. The information stays private and is used to improve search results.<br>Searches include general knowledge queries and requests to do things like play music and get directions.")
                    + " <a href='privacy' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("About Search & Privacy…") + "</a>"
                onLinkActivated: page.showPrivacyHelp()
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 51.5
            Label {
                x: Look.boxPadding
                y: 11
                text: qsTr("Results from System")
            }
            Label {
                x: Look.boxPadding
                y: 28
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Allows items and their content to appear in Spotlight.")
            }
        }
        Repeater {
            model: [
                { kind: "apps", name: qsTr("Apps") },
                { kind: "clipboard", name: qsTr("Clipboard") },
                { kind: "files", name: qsTr("Files") },
                { kind: "folders", name: qsTr("Folders") },
            ]
            FormRow {
                id: kind
                required property var modelData
                height: 35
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
        FormRow {
            label: qsTr("Results from Apps")
            description: qsTr("Allows content from apps to appear in Spotlight.")
        }
        Repeater {
            model: [
                { kind: "calculator", name: qsTr("Calculator"), icon: "accessories-calculator" },
                { kind: "calendar", name: qsTr("Calendar"), icon: "org.ambrosia.calendar" },
                { kind: "contacts", name: qsTr("Contacts"), icon: "org.ambrosia.mail" },
                { kind: "mail", name: qsTr("Mail"), icon: "org.ambrosia.mail" },
                { kind: "music", name: qsTr("Music"), icon: "org.ambrosia.music" },
                { kind: "notes", name: qsTr("Notes"), icon: "org.ambrosia.notes" },
                { kind: "reminders", name: qsTr("Reminders"), icon: "org.ambrosia.reminders" },
                { kind: "settings", name: qsTr("System Settings"), icon: "org.ambrosia.settings" },
                { kind: "web", name: qsTr("Websites"), icon: "internet-web-browser" },
            ]
            Item {
                id: app
                required property var modelData
                width: parent.width
                height: 41
                Image {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    sourceSize: Qt.size(40, 40)
                    source: "image://icon/" + app.modelData.icon
                }
                Label {
                    x: 38
                    anchors.verticalCenter: parent.verticalCenter
                    text: app.modelData.name
                }
                Switch {
                    x: parent.width - Look.boxPadding - width
                    anchors.verticalCenter: parent.verticalCenter
                    checked: !page.off.includes(app.modelData.kind)
                    onToggled: page.allow(app.modelData.kind, !checked)
                }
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
        id: confirmSheet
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
                text: qsTr("Cancel")
                onClicked: confirmSheet.close()
            },
            PushButton {
                text: confirmSheet.acceptText
                primary: true
                onClicked: confirmSheet.accepted()
            }
        ]
    }
}
