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
    // Only real Accessibility features backed by Ambrosia's live shell & KWin (⌥⌘F5).
    readonly property var shortcutFeatures: [
        { key: "zoom", label: qsTr("Zoom") },
        { key: "invertColors", label: qsTr("Invert Colors") },
        { key: "increaseContrast", label: qsTr("Increase Contrast") },
        { key: "reduceTransparency", label: qsTr("Reduce Transparency") },
        { key: "colorFilters", label: qsTr("Color Filters") },
        { key: "reduceMotion", label: qsTr("Reduce Motion") },
    ]
    function shortcutIndexFor(prefVal) {
        if (typeof prefVal === "string") {
            const idx = shortcutFeatures.findIndex(f => f.key === prefVal);
            return idx >= 0 ? idx : 1;
        }
        const n = Number(prefVal);
        return (!isNaN(n) && n >= 0 && n < shortcutFeatures.length) ? n : 1;
    }

    readonly property var sections: [
        { name: qsTr("Vision"), rows: [
            { id: "voiceover", name: qsTr("VoiceOver"), glyph: "voiceOver", tint: "black", pref: "a11yVoiceOver", note: qsTr("Hear descriptions of every item on the screen and control this computer using your keyboard or gestures.") },
            { id: "zoom", name: qsTr("Zoom"), glyph: "zoom", tint: "black", subpage: true },
            { id: "hovertext", name: qsTr("Hover Text"), glyph: "hoverText", tint: "blue", pref: "a11yHoverText", note: qsTr("Display a larger, high-resolution version of text under the pointer when pressing the activation key.") },
            { id: "display", name: qsTr("Display"), glyph: "a11yDisplay", tint: "blue", subpage: true },
            { id: "motion", name: qsTr("Motion"), glyph: "motion", tint: "green", subpage: true },
            { id: "readspeak", name: qsTr("Read & Speak"), glyph: "readSpeak", tint: "black", pref: "a11yReadSpeak", note: qsTr("Speak selected text, items under the pointer, or announcements aloud.") },
            { id: "audiodesc", name: qsTr("Audio Descriptions"), glyph: "audioDesc", tint: "blue", pref: "a11yAudioDesc", note: qsTr("Play audio descriptions of visual content in media when available.") },
        ] },
        { name: qsTr("Physical and Motor"), rows: [
            { id: "voicecontrol", name: qsTr("Voice Control"), glyph: "voiceWave", tint: "blue", pref: "a11yVoiceControl", note: qsTr("Navigate and interact with this computer using spoken commands.") },
            { id: "keyboard", name: qsTr("Keyboard"), glyph: "keyboard", tint: "gray", subpage: true },
            { id: "pointer", name: qsTr("Pointer Control"), glyph: "mouse", tint: "gray", subpage: true },
            { id: "switchcontrol", name: qsTr("Switch Control"), glyph: "switchGrid", tint: "black", pref: "a11ySwitchControl", note: qsTr("Control this computer using adaptive switches and scanning.") },
            { id: "touch", name: qsTr("Touch"), glyph: "touchHand", tint: "blue", pref: "a11yTouch", note: qsTr("Adjust touch and gesture accommodations for connected touch input devices.") },
        ] },
        { name: qsTr("Hearing"), rows: [
            { id: "hearingdevices", name: qsTr("Hearing Devices"), glyph: "hearing", tint: "blue", pref: "a11yHearingDevices", note: qsTr("Pair and configure compatible Bluetooth hearing devices.") },
            { id: "audio", name: qsTr("Audio"), glyph: "sound", tint: "red", subpage: true },
            { id: "rtt", name: qsTr("RTT"), glyph: "rttPhone", tint: "green", pref: "a11yRtt", note: qsTr("Enable Real-Time Text (RTT) during voice calls.") },
            { id: "subtitles", name: qsTr("Subtitles and Captioning"), glyph: "subtitles", tint: "blue", pref: "a11ySubtitles", note: qsTr("Prefer closed captions and SDH subtitles when available in media.") },
            { id: "livecaptions", name: qsTr("Live Captions"), glyph: "liveCaptions", tint: "blue", pref: "a11yLiveCaptions", note: qsTr("Generate real-time captions for spoken audio on this computer.") },
            { id: "namerecog", name: qsTr("Name Recognition"), glyph: "nameRecog", tint: "blue", pref: "a11yNameRecognition", note: qsTr("Listen continuously for your name and alert you when it is spoken.") },
        ] },
        { name: qsTr("Speech"), rows: [
            { id: "livespeech", name: qsTr("Live Speech"), glyph: "liveSpeech", tint: "black", pref: "a11yLiveSpeech", note: qsTr("Type phrases to have them spoken aloud during calls or in-person conversations.") },
            { id: "personalvoice", name: qsTr("Personal Voice"), glyph: "personalVoice", tint: "blue", pref: "a11yPersonalVoice", note: qsTr("Create a synthesized voice stored locally on this computer for Live Speech.") },
            { id: "vocalshortcuts", name: qsTr("Vocal Shortcuts"), glyph: "vocalShortcuts", tint: "black", pref: "a11yVocalShortcuts", note: qsTr("Assign custom spoken phrases to trigger actions and shortcuts.") },
        ] },
        { name: qsTr("General"), rows: [
            { id: "assistant", name: qsTr("Voice Assistant"), glyph: "sparkles", tint: "purple", pref: "a11yTypeAssistant", note: qsTr("Type requests instead of speaking and configure accessibility feedback.") },
            { id: "shortcut", name: qsTr("Shortcut"), glyph: "a11yShortcut", tint: "blue", pref: "a11yShortcut", note: qsTr("Choose accessibility features toggled by pressing Option-Command-F5.") },
        ] },
    ]

    Box {
        Item {
            width: parent.width
            height: 65.5
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                glyph: "accessibility"
                tint: "blue"
                size: 26
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 10.5
                spacing: 0.5
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Accessibility")
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    textFormat: Text.RichText
                    text: qsTr("Personalize this computer in ways that work best for you with accessibility features for vision, hearing, motor, speech, and cognition.")
                        + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#409bfe" : "#0068da") + ";'>" + qsTr("Learn more…") + "</a>"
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
                        objectName: "a11yRow_" + row.modelData.id
                        width: parent ? parent.width : Look.boxWidth
                        height: 42
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: row.modelData.name
                        function activate() {
                            if (row.modelData.subpage) {
                                page.settings.choose("accessibility-options?" + row.modelData.id);
                            } else if (row.modelData.id === "shortcut") {
                                shortcutPicker.selectedIndex = page.shortcutIndexFor(Preferences.all.a11yShortcutFeature);
                                shortcutSheet.open = true;
                            } else {
                                page.activeToggleRow = row.modelData;
                                featureSheet.open = true;
                            }
                        }
                        Keys.onSpacePressed: (event) => { row.activate(); event.accepted = true; }
                        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } row.activate(); event.accepted = true; }
                        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } row.activate(); event.accepted = true; }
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
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            glyph: row.modelData.glyph
                            tint: row.modelData.tint
                        }
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 40
                            anchors.right: a11yChevron.left
                            anchors.rightMargin: 8
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            text: row.modelData.name
                        }
                        Glyph {
                            id: a11yChevron
                            anchors.right: parent.right
                            anchors.rightMargin: Look.chevronRight - 3
                            anchors.verticalCenter: parent.verticalCenter
                            name: "chevronRight"
                            size: 14.5
                            color: Look.dark ? "#686767" : "#bfbfbf"
                        }
                        MouseArea {
                            objectName: "a11yRow_" + row.modelData.id
                            anchors.fill: parent
                            onClicked: row.activate()
                        }
                    }
                }
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 34.5
        HelpButton {
            anchors.right: parent.right
            y: 10.5
            topic: "accessibility"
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
            FormRow {
                visible: page.activeToggleRow?.id === "readspeak"
                label: qsTr("System Voice")
                PushButton {
                    objectName: "a11yVoiceSettingsBtn"
                    text: qsTr("Customize…")
                    onClicked: {
                        const r = Preferences.all.speechRate ?? 0.5;
                        const v = Preferences.all.speechVolume ?? 1.0;
                        voiceDialog.speechRate = r;
                        voiceDialog.customRate = Math.abs(r - 0.5) > 0.005;
                        voiceDialog.speechVolume = v;
                        voiceDialog.customVolume = v < 0.995;
                        voiceSheet.open = true;
                    }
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

    Sheet {
        id: shortcutSheet
        objectName: "a11yShortcutSheet"
        settings: page.settings
        chromeless: true
        sheetWidth: 500
        onAccepted: shortcutPicker.submit()
        AccessibilityShortcutPickerSheet {
            id: shortcutPicker
            objectName: "a11yShortcutPicker"
            hostedInSheet: true
            shortcuts: page.shortcutFeatures.map(f => f.label)
            onCancelled: shortcutSheet.close()
            onAccepted: (idx) => {
                if (idx >= 0 && idx < page.shortcutFeatures.length) {
                    Preferences.set("a11yShortcutFeature", page.shortcutFeatures[idx].key);
                    Preferences.set("a11yShortcut", true);
                }
                shortcutSheet.close();
            }
        }
    }

    Sheet {
        id: voiceSheet
        objectName: "a11yVoiceSheetHost"
        settings: page.settings
        chromeless: true
        sheetWidth: 379
        onAccepted: voiceDialog.accepted()
        AccessibilityVoiceSettingsSheet {
            id: voiceDialog
            objectName: "a11yVoiceDialog"
            hostedInSheet: true
            dark: Look.dark
            onPlayRequested: {
                const effRate = customRate ? speechRate : 0.5;
                const effVol = customVolume ? speechVolume : 1.0;
                App.previewSpeech(effRate, effVol, qsTr("Hello, this is Ambrosia system speech."));
            }
            onCancelled: voiceSheet.close()
            onAccepted: {
                const nextRate = customRate ? Math.round(speechRate * 100) / 100 : 0.5;
                const nextVol = customVolume ? Math.round(speechVolume * 100) / 100 : 1.0;
                Preferences.set("speechRate", nextRate);
                Preferences.set("speechVolume", nextVol);
                voiceSheet.close();
            }
        }
    }
}
