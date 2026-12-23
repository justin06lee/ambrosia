import QtQuick
import Ambrosia
import Settings

// Accessibility, as macOS 26 System Settings lays it out: header card with
// Learn more…, Vision (VoiceOver, Zoom, Hover Text, Display, Motion, Read &
// Speak, Audio Descriptions), Physical and Motor (Voice Control, Keyboard,
// Pointer Control), and Hearing (Audio).
Page {
    id: page

    property var activeToggleRow: null

    readonly property var sections: [
        { name: qsTr("Vision"), rows: [
            { id: "voiceover", name: qsTr("VoiceOver"), glyph: "voiceOver", tint: "black", pref: "a11yVoiceOver", note: qsTr("Hear descriptions of every item on the screen and control this computer using your keyboard or gestures.") },
            { id: "zoom", name: qsTr("Zoom"), glyph: "search", tint: "black", subpage: true },
            { id: "hovertext", name: qsTr("Hover Text"), glyph: "hoverText", tint: "blue", pref: "a11yHoverText", note: qsTr("Display a larger, high-resolution version of text under the pointer when pressing the activation key.") },
            { id: "display", name: qsTr("Display"), glyph: "displays", tint: "blue", subpage: true },
            { id: "motion", name: qsTr("Motion"), glyph: "play", tint: "green", subpage: true },
            { id: "readspeak", name: qsTr("Read & Speak"), glyph: "readSpeak", tint: "black", pref: "a11yReadSpeak", note: qsTr("Speak selected text, items under the pointer, or announcements aloud.") },
            { id: "audiodesc", name: qsTr("Audio Descriptions"), glyph: "audioDesc", tint: "blue", pref: "a11yAudioDesc", note: qsTr("Play audio descriptions of visual content in media when available.") },
        ] },
        { name: qsTr("Physical and Motor"), rows: [
            { id: "voicecontrol", name: qsTr("Voice Control"), glyph: "voiceWave", tint: "blue", pref: "a11yVoiceControl", note: qsTr("Navigate and interact with this computer using spoken commands.") },
            { id: "keyboard", name: qsTr("Keyboard"), glyph: "keyboard", tint: "gray", subpage: true },
            { id: "pointer", name: qsTr("Pointer Control"), glyph: "mouse", tint: "blue", subpage: true },
        ] },
        { name: qsTr("Hearing"), rows: [
            { id: "audio", name: qsTr("Audio"), glyph: "sound", tint: "red", subpage: true },
        ] },
    ]

    Box {
        Item {
            width: parent.width
            height: 65.5
            PaneIcon {
                x: Look.boxPadding
                y: Look.boxPadding
                glyph: "accessibility"
                tint: "blue"
                size: 28
            }
            Column {
                x: 48
                y: Look.boxPadding
                width: parent.width - x - Look.boxPadding
                spacing: 2
                Label {
                    text: qsTr("Accessibility")
                    font.weight: 600
                }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    textFormat: Text.RichText
                    text: qsTr("Personalize this computer in ways that work best for you with accessibility features for vision, hearing, motor, speech, and cognition.")
                        + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("Learn more…") + "</a>"
                    onLinkActivated: if (page.settings && page.settings.showHelp) page.settings.showHelp("accessibility")
                }
            }
        }
    }
    Repeater {
        model: page.sections
        Column {
            id: section
            required property var modelData
            width: Look.boxWidth
            spacing: 0
            SectionHeading {
                text: section.modelData.name
            }
            Item { width: 1; height: 10 }
            Box {
                Repeater {
                    model: section.modelData.rows
                    Item {
                        id: row
                        required property var modelData
                        width: parent ? parent.width : Look.boxWidth
                        height: 42
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: row.modelData.name
                        function activate() {
                            if (row.modelData.subpage) {
                                page.settings.choose("accessibility-options?" + row.modelData.id);
                            } else {
                                page.activeToggleRow = row.modelData;
                                featureSheet.open = true;
                            }
                        }
                        Keys.onSpacePressed: (event) => { row.activate(); event.accepted = true; }
                        Keys.onReturnPressed: (event) => { row.activate(); event.accepted = true; }
                        Keys.onEnterPressed: (event) => { row.activate(); event.accepted = true; }
                        Rectangle {
                            visible: row.activeFocus
                            anchors.fill: parent
                            anchors.margins: 2
                            radius: 6
                            color: "transparent"
                            border.width: 2
                            border.color: Look.focusRing
                        }
                        PaneIcon {
                            x: Look.navIconX
                            anchors.verticalCenter: parent.verticalCenter
                            glyph: row.modelData.glyph
                            tint: row.modelData.tint
                        }
                        Label {
                            x: Look.navLabelX
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.name
                        }
                        Glyph {
                            x: row.width - Look.chevronRight - width + 3
                            anchors.verticalCenter: parent.verticalCenter
                            name: "chevronRight"
                            size: 12
                            color: Theme.color.label.tertiary
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: row.activate()
                        }
                    }
                }
            }
        }
    }

    Sheet {
        id: featureSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: page.activeToggleRow?.name ?? ""
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: page.activeToggleRow?.note ?? ""
        }
        Box {
            width: parent.width
            FormRow {
                label: page.activeToggleRow?.name ?? ""
                Switch {
                    checked: page.activeToggleRow ? (Preferences.all[page.activeToggleRow.pref] ?? false) : false
                    onToggled: if (page.activeToggleRow) Preferences.set(page.activeToggleRow.pref, !checked)
                }
            }
            FormRow {
                visible: page.activeToggleRow?.id === "readspeak"
                height: 48
                label: qsTr("Speaking rate")
                Slider {
                    trackWidth: 150
                    ticks: 5
                    captions: [qsTr("Slow"), qsTr("Fast")]
                    value: Preferences.all.speechRate ?? 0.5
                    onMoved: v => Preferences.set("speechRate", Math.round(v * 100) / 100)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: featureSheet.accepted()
            }
        ]
    }
}
