import QtQuick
import Ambrosia
import Settings

// macOS 27 Keyboard Shortcuts sheet: sidebar of categories (Launchpad & Dock,
// Mission Control, Screenshots, Spotlight, Windows, System, Modifier Keys) with
// interactive shortcut checkboxes, Modifier Keys remapping, Restore Defaults,
// and an optional System Shortcuts… jump to KDE's kcm_keys for custom bindings.
Sheet {
    id: sheet

    property string category: "dock"
    property string recordingId: ""

    readonly property var categories: [
        { id: "dock",          name: qsTr("Launchpad & Dock") },
        { id: "mission",       name: qsTr("Mission Control") },
        { id: "screenshots",   name: qsTr("Screenshots") },
        { id: "spotlight",     name: qsTr("Spotlight") },
        { id: "accessibility", name: qsTr("Accessibility") },
        { id: "windows",       name: qsTr("Windows") },
        { id: "system",        name: qsTr("System") },
        { id: "modifiers",     name: qsTr("Modifier Keys") },
    ]

    readonly property var shortcutsByCategory: ({
        dock: [
            { id: "dock.autohide", name: qsTr("Turn Dock Hiding On/Off"), keys: "⌥⌘D" },
        ],
        mission: [
            { id: "mc.overview", name: qsTr("Mission Control"), keys: "⌃↑" },
            { id: "mc.appwindows", name: qsTr("Application Windows"), keys: "⌃↓" },
            { id: "mc.desktop", name: qsTr("Show Desktop"), keys: "F11" },
            { id: "mc.left", name: qsTr("Move left a space"), keys: "⌃←" },
            { id: "mc.right", name: qsTr("Move right a space"), keys: "⌃→" },
            { id: "mc.d1", name: qsTr("Switch to Desktop 1"), keys: "⌃1" },
            { id: "mc.d2", name: qsTr("Switch to Desktop 2"), keys: "⌃2" },
            { id: "mc.d3", name: qsTr("Switch to Desktop 3"), keys: "⌃3" },
            { id: "mc.d4", name: qsTr("Switch to Desktop 4"), keys: "⌃4" },
        ],
        screenshots: [
            { id: "shot.screen.file", name: qsTr("Save picture of screen as a file"), keys: "⇧⌘3" },
            { id: "shot.screen.clip", name: qsTr("Copy picture of screen to clipboard"), keys: "⌃⇧⌘3" },
            { id: "shot.area.file", name: qsTr("Save picture of selected area as a file"), keys: "⇧⌘4" },
            { id: "shot.area.clip", name: qsTr("Copy picture of selected area to clipboard"), keys: "⌃⇧⌘4" },
            { id: "shot.options", name: qsTr("Screenshot and recording options"), keys: "⇧⌘5" },
        ],
        spotlight: [
            { id: "spot.search", name: qsTr("Show Spotlight search"), keys: "⌘Space" },
            { id: "spot.finder", name: qsTr("Show Finder search window"), keys: "⌥⌘Space" },
        ],
        accessibility: [
            { id: "a11y.zoom", name: qsTr("Turn zoom on or off"), keys: "⌥⌘8" },
            { id: "a11y.invert", name: qsTr("Invert colors"), keys: "⌃⌥⌘8" },
            { id: "a11y.contrast", name: qsTr("Increase contrast"), keys: "⌃⌥⌘." },
            { id: "a11y.voiceover", name: qsTr("Turn VoiceOver on or off"), keys: "⌘F5" },
        ],
        windows: [
            { id: "win.left", name: qsTr("Tile Window to Left of Screen"), keys: "⌃⌥←" },
            { id: "win.right", name: qsTr("Tile Window to Right of Screen"), keys: "⌃⌥→" },
            { id: "win.fill", name: qsTr("Fill Window"), keys: "⌃⌥F" },
            { id: "win.center", name: qsTr("Center Window"), keys: "⌃⌥C" },
            { id: "win.restore", name: qsTr("Return to Previous Size"), keys: "⌃⌥R" },
            { id: "win.switcher", name: qsTr("Switch Between Applications"), keys: "⌘⇥" },
            { id: "win.cycle", name: qsTr("Move Focus to Next Window"), keys: "⌘`" },
        ],
        system: [
            { id: "sys.lock", name: qsTr("Lock Screen"), keys: "⌃⌘Q" },
            { id: "sys.emoji", name: qsTr("Emoji & Symbols"), keys: "⌃⌘Space" },
            { id: "sys.forcequit", name: qsTr("Force Quit Applications"), keys: "⌥⌘⎋" },
            { id: "sys.quicknote", name: qsTr("Quick Note"), keys: "Fn Q" },
        ],
    })

    readonly property var modifierChoices: [
        { text: qsTr("Caps Lock (⇪)"), value: "caps" },
        { text: qsTr("Control (⌃)"), value: "ctrl" },
        { text: qsTr("Option (⌥)"), value: "alt" },
        { text: qsTr("Command (⌘)"), value: "meta" },
        { text: qsTr("Escape (⎋)"), value: "esc" },
        { text: qsTr("No Action"), value: "none" },
    ]

    function disabledList() {
        return Array.from(Preferences.all.disabledShortcuts ?? []);
    }
    function isEnabled(shortcutId) {
        return !disabledList().includes(shortcutId);
    }
    function toggleShortcut(shortcutId) {
        const cur = disabledList();
        const next = cur.includes(shortcutId)
            ? cur.filter(id => id !== shortcutId)
            : cur.concat([shortcutId]);
        Preferences.set("disabledShortcuts", next);
    }
    function customShortcutsMap() {
        const raw = Preferences.all.customShortcuts;
        return (raw && typeof raw === "object") ? Object.assign({}, raw) : {};
    }
    function keysFor(item) {
        const custom = customShortcutsMap()[item.id];
        return (typeof custom === "string" && custom.length > 0) ? custom : item.keys;
    }
    function setCustomShortcut(shortcutId, combo) {
        const next = customShortcutsMap();
        if (!combo) delete next[shortcutId];
        else next[shortcutId] = combo;
        Preferences.set("customShortcuts", next);
    }
    function formatKeyEvent(event) {
        const k = event.key;
        if (k === Qt.Key_Control || k === Qt.Key_Shift || k === Qt.Key_Alt || k === Qt.Key_Meta || k === Qt.Key_AltGr)
            return "";
        let prefix = "";
        if (event.modifiers & Qt.ControlModifier) prefix += "⌃";
        if (event.modifiers & Qt.AltModifier) prefix += "⌥";
        if (event.modifiers & Qt.ShiftModifier) prefix += "⇧";
        if (event.modifiers & Qt.MetaModifier) prefix += "⌘";
        const specials = {};
        specials[Qt.Key_Space] = "Space";
        specials[Qt.Key_Tab] = "⇥";
        specials[Qt.Key_Backtab] = "⇥";
        specials[Qt.Key_Return] = "↩";
        specials[Qt.Key_Enter] = "↩";
        specials[Qt.Key_Left] = "←";
        specials[Qt.Key_Right] = "→";
        specials[Qt.Key_Up] = "↑";
        specials[Qt.Key_Down] = "↓";
        specials[Qt.Key_Backspace] = "⌫";
        specials[Qt.Key_Delete] = "⌦";
        let keyLabel = specials[k] || "";
        if (!keyLabel && k >= Qt.Key_F1 && k <= Qt.Key_F12)
            keyLabel = "F" + (k - Qt.Key_F1 + 1);
        if (!keyLabel && event.text && event.text.trim().length === 1)
            keyLabel = event.text.toUpperCase();
        if (!keyLabel) return "";
        if (!prefix && !(k >= Qt.Key_F1 && k <= Qt.Key_F12)) return "";
        return prefix + keyLabel;
    }
    function modifierMap() {
        return Object.assign({ caps: "caps", ctrl: "ctrl", alt: "alt", meta: "meta" }, Preferences.all.modifierKeyMap ?? {});
    }
    function setModifier(key, value) {
        const next = modifierMap();
        next[key] = value;
        Preferences.set("modifierKeyMap", next);
    }
    function restoreDefaults() {
        recordingId = "";
        Preferences.set("disabledShortcuts", []);
        Preferences.set("customShortcuts", {});
        Preferences.set("modifierKeyMap", { caps: "caps", ctrl: "ctrl", alt: "alt", meta: "meta" });
    }

    sheetWidth: 640
    pageX: 200
    bodyHeight: 370
    onOpenChanged: if (!open) recordingId = ""
    onCategoryChanged: recordingId = ""
    onAccepted: {
        if (recordingId !== "") {
            recordingId = "";
            return;
        }
        close();
    }

    side: Column {
        x: 10
        y: 10
        width: parent.width - 20
        spacing: 2
        Repeater {
            model: sheet.categories
            Rectangle {
                id: catRow
                required property var modelData
                readonly property bool chosen: sheet.category === modelData.id
                width: parent.width
                height: Look.row
                radius: Look.rowRadius
                color: chosen ? Look.accentBlue : "transparent"

                Label {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 16
                    elide: Text.ElideRight
                    text: catRow.modelData.name
                    font.weight: catRow.chosen ? 500 : 400
                    color: catRow.chosen ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: sheet.category = catRow.modelData.id
                }
            }
        }
    }

    // Shortcut rows for categories 1..6.
    Box {
        visible: sheet.category !== "modifiers"
        width: parent.width
        Repeater {
            model: sheet.shortcutsByCategory[sheet.category] ?? []
            Item {
                id: scRow
                required property var modelData
                width: parent.width
                height: 36

                CheckBox {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    checked: sheet.isEnabled(scRow.modelData.id)
                    text: scRow.modelData.name
                    onToggled: sheet.toggleShortcut(scRow.modelData.id)
                }
                Rectangle {
                    id: keyPill
                    readonly property bool recording: sheet.recordingId === scRow.modelData.id
                    anchors { right: parent.right; rightMargin: Look.boxPadding; verticalCenter: parent.verticalCenter }
                    width: Math.max(44, keyLabel.implicitWidth + 14)
                    height: 22
                    radius: 5
                    color: recording
                        ? Look.accentBlue
                        : keyMa.containsMouse ? (Theme.dark ? "#3b3a39" : "#e8e8e8") : "transparent"
                    border.width: recording ? 1 : (keyMa.containsMouse ? 0.5 : 0)
                    border.color: recording ? Look.accentBlue : (Theme.dark ? "#545352" : "#d0d0d0")
                    focus: recording
                    Keys.onPressed: (event) => {
                        if (!keyPill.recording) return;
                        event.accepted = true;
                        if (event.key === Qt.Key_Escape) {
                            sheet.recordingId = "";
                            return;
                        }
                        if ((event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) && event.modifiers === Qt.NoModifier) {
                            sheet.setCustomShortcut(scRow.modelData.id, "");
                            sheet.recordingId = "";
                            return;
                        }
                        const combo = sheet.formatKeyEvent(event);
                        if (combo !== "") {
                            sheet.setCustomShortcut(scRow.modelData.id, combo);
                            sheet.recordingId = "";
                        }
                    }

                    Label {
                        id: keyLabel
                        anchors.centerIn: parent
                        text: keyPill.recording ? qsTr("Type shortcut…") : sheet.keysFor(scRow.modelData)
                        font.features: ({ "tnum": 1 })
                        color: keyPill.recording
                            ? "#ffffff"
                            : sheet.isEnabled(scRow.modelData.id) ? Theme.color.label.secondary : Theme.color.label.tertiary
                    }
                    MouseArea {
                        id: keyMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (keyPill.recording) {
                                sheet.recordingId = "";
                            } else {
                                sheet.recordingId = scRow.modelData.id;
                                keyPill.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }
    }

    // Modifier Keys remapping pane.
    Box {
        visible: sheet.category === "modifiers"
        width: parent.width
        FormRow {
            label: qsTr("Caps Lock (⇪) key")
            PopUpButton {
                items: sheet.modifierChoices
                current: sheet.modifierMap().caps
                onChosen: (v) => sheet.setModifier("caps", v)
            }
        }
        FormRow {
            label: qsTr("Control (⌃) key")
            PopUpButton {
                items: sheet.modifierChoices
                current: sheet.modifierMap().ctrl
                onChosen: (v) => sheet.setModifier("ctrl", v)
            }
        }
        FormRow {
            label: qsTr("Option (⌥) key")
            PopUpButton {
                items: sheet.modifierChoices
                current: sheet.modifierMap().alt
                onChosen: (v) => sheet.setModifier("alt", v)
            }
        }
        FormRow {
            label: qsTr("Command (⌘) key")
            PopUpButton {
                items: sheet.modifierChoices
                current: sheet.modifierMap().meta
                onChosen: (v) => sheet.setModifier("meta", v)
            }
        }
    }

    Label {
        visible: sheet.category === "modifiers"
        width: parent.width
        wrapMode: Text.WordWrap
        style: Theme.text.caption
        color: Theme.color.label.secondary
        text: qsTr("Ambrosia maps Command (⌘) shortcuts system-wide across KWin, the menu bar, and native apps.")
    }

    leading: [
        PushButton {
            text: qsTr("Restore Defaults")
            onClicked: sheet.restoreDefaults()
        },
        PushButton {
            visible: App.hasModule("kcm_keys")
            text: qsTr("System Shortcuts…")
            onClicked: App.openModule("kcm_keys")
        }
    ]
    trailing: [
        PushButton {
            primary: true
            minimumWidth: 70
            text: qsTr("Done")
            onClicked: sheet.accepted()
        }
    ]
}
