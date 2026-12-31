import QtQuick
import Ambrosia
import Settings

// macOS 27 Keyboard Shortcuts reference sheet: lists Ambrosia's active KWin and
// shell shortcuts by category and links straight to KDE's kcm_keys / kcm_keyboard
// for real remapping. Per-row toggling, inline recording, and Modifier Keys
// remapping are read-only here because KWin/keyd own the live bindings.
Sheet {
    id: sheet

    property string category: "dock"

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

    sheetWidth: 640
    pageX: 200
    bodyHeight: 370
    onAccepted: close()

    side: Column {
        anchors.left: parent.left; anchors.leftMargin: 10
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
                    anchors.left: parent.left; anchors.leftMargin: 10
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

    Label {
        visible: sheet.category !== "modifiers"
        width: parent.width
        wrapMode: Text.WordWrap
        style: Theme.text.caption
        color: Theme.color.label.secondary
        text: qsTr("Ambrosia’s built-in shortcuts (read-only). Open System Shortcuts… to customize or disable KWin shortcuts.")
    }

    // Read-only shortcut reference rows for categories 1..7.
    Box {
        objectName: "kbdShortcutRefBox"
        visible: sheet.category !== "modifiers"
        width: parent.width
        Repeater {
            model: sheet.shortcutsByCategory[sheet.category] ?? []
            Item {
                id: scRow
                required property var modelData
                width: parent.width
                height: 36

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: keyLabel.left
                    anchors.rightMargin: 12
                    elide: Text.ElideRight
                    text: scRow.modelData.name
                }
                Label {
                    id: keyLabel
                    anchors { right: parent.right; rightMargin: Look.boxPadding; verticalCenter: parent.verticalCenter }
                    text: scRow.modelData.keys
                    font.features: ({ "tnum": 1 })
                    color: Theme.color.label.secondary
                }
            }
        }
    }

    // Modifier Keys (read-only: keyd/XKB owns live modifier remapping).
    Box {
        objectName: "kbdModifiersBox"
        visible: sheet.category === "modifiers"
        width: parent.width
        enabled: false
        opacity: 0.55
        FormRow {
            label: qsTr("Caps Lock (⇪) key")
            Label { color: Theme.color.label.secondary; text: qsTr("Not available") }
        }
        FormRow {
            label: qsTr("Control (⌃) key")
            Label { color: Theme.color.label.secondary; text: qsTr("Not available") }
        }
        FormRow {
            label: qsTr("Option (⌥) key")
            Label { color: Theme.color.label.secondary; text: qsTr("Not available") }
        }
        FormRow {
            label: qsTr("Command (⌘) key")
            Label { color: Theme.color.label.secondary; text: qsTr("Not available") }
        }
    }

    Label {
        visible: sheet.category === "modifiers"
        width: parent.width
        wrapMode: Text.WordWrap
        style: Theme.text.caption
        color: Theme.color.label.secondary
        text: qsTr("In-sheet modifier remapping is not available. Ambrosia maps Command (⌘) via keyd; use KDE Keyboard settings for XKB layout options.")
    }

    leading: [
        PushButton {
            visible: App.hasModule("kcm_keys")
            text: qsTr("System Shortcuts…")
            onClicked: App.openModule("kcm_keys")
        },
        PushButton {
            visible: sheet.category === "modifiers" && App.hasModule("kcm_keyboard")
            text: qsTr("Keyboard Settings…")
            onClicked: App.openModule("kcm_keyboard")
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
