import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Messages

// Messages Settings (Messages ▸ Settings…, ⌘,), calibrated to macOS 27.3 Golden Gate
// PreferencesWindow true-sRGB palette (598×641 pt General body, 3 tabs).
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    wide: 598
    ground: dark ? "#292623" : "#ffffff"
    strip: dark ? "#312e2d" : "#ffffff"
    hairline: dark ? "#3a3837" : "#e8e8e8"
    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "iMessage", glyph: "bubble", page: imessage },
        { title: "Shared with You", glyph: "people", page: shared },
    ]

    readonly property color btnFace: dark ? "#3b3938" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4846" : "#dcdcdc"
    readonly property color fieldBg: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: dark ? "#3a3837" : "#e0e0e0"
    readonly property color sepColor: dark ? "#474643" : "#e8e8e8"
    readonly property color sliderTrack: dark ? "#41403d" : "#e9e9e9"
    readonly property color sliderFillInactive: dark ? "#5d5d5d" : "#d0d0d0"
    readonly property color chkOff: dark ? "#41403d" : "#e9e9e9"

    component Name: Text {
        property real topY: 0
        x: 198.5 - implicitWidth
        y: topY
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
        Keys.onReturnPressed: if (enabled) fb.clicked()
        Keys.onEnterPressed: if (enabled) fb.clicked()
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

    component NameInput: Rectangle {
        id: ni
        property string value: ""
        property string placeholder: ""
        signal edited(string text)
        width: 115
        height: 24
        radius: 6
        color: settings.fieldBg
        border.width: 1
        border.color: ti.activeFocus ? settings.accent : ((Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : settings.fieldRim)
        TextInput {
            id: ti
            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
            verticalAlignment: TextInput.AlignVCenter
            text: ni.value
            color: settings.colors.label.primary
            selectionColor: Theme.textHighlight
            selectedTextColor: settings.colors.label.primary
            selectByMouse: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: ni.edited(text)
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; niMenu.open(); }
            }
            Platform.Menu {
                id: niMenu
                onAboutToShow: settings.menusOpen++
                onAboutToHide: settings.menusOpen = Math.max(0, settings.menusOpen - 1)
                Platform.MenuItem { text: "Undo"; enabled: ti.canUndo; onTriggered: { ti.undo(); ni.edited(ti.text); } }
                Platform.MenuItem { text: "Redo"; enabled: ti.canRedo; onTriggered: { ti.redo(); ni.edited(ti.text); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: "Cut"; enabled: ti.selectedText.length > 0; onTriggered: { ti.cut(); ni.edited(ti.text); } }
                Platform.MenuItem { text: "Copy"; enabled: ti.selectedText.length > 0; onTriggered: ti.copy() }
                Platform.MenuItem { text: "Paste"; enabled: ti.canPaste; onTriggered: { ti.paste(); ni.edited(ti.text); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: "Select All"; enabled: ti.text.length > 0; onTriggered: ti.selectAll() }
            }
        }
        Text {
            visible: ti.text.length === 0 && ni.placeholder.length > 0
            anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
            text: ni.placeholder
            color: settings.colors.label.tertiary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
    }

    component Check: PrefCheck {
        dark: settings.dark
        front: settings.looksActive
        offFill: settings.chkOff
    }

    component Popup: PrefPopup {
        dark: settings.dark
        color: settings.btnFace
        width: 242.5
        height: 24
    }

    Component {
        id: general
        Item {
            implicitHeight: 641

            // Name & Photo Sharing
            Name { text: "Name:"; topY: 97 }
            NameInput {
                x: 204.5; y: 92
                value: Prefs.firstName
                onEdited: (t) => Prefs.firstName = t
            }
            NameInput {
                x: 327.5; y: 92
                value: Prefs.lastName
                onEdited: (t) => Prefs.lastName = t
            }
            Check {
                x: 204.5; y: 127
                text: "Share Name and Photo"
                checked: Prefs.shareNamePhoto
                onToggled: Prefs.shareNamePhoto = !Prefs.shareNamePhoto
            }
            Name { text: "Share Automatically:"; topY: 157 }
            Popup {
                x: 204.5; y: 153
                items: [
                    { text: "Contacts Only", value: "contacts" },
                    { text: "Always Ask", value: "ask" },
                ]
                current: Prefs.shareAutomatically
                onChosen: (v) => Prefs.shareAutomatically = v
            }

            Rectangle {
                x: 20; y: 194.5
                width: 559.5; height: 1
                color: settings.sepColor
            }

            // Retention & Unknown Senders
            Name { text: "Keep messages:"; topY: 217 }
            Popup {
                x: 204.5; y: 213
                items: [
                    { text: "30 Days", value: "30days" },
                    { text: "1 Year", value: "1year" },
                    { text: "Forever", value: "forever" },
                ]
                current: Prefs.keepMessages
                onChosen: (v) => Prefs.keepMessages = v
            }
            Name { text: "Unknown senders:"; topY: 250 }
            Check {
                x: 204.5; y: 250
                text: "Screen unknown senders"
                checked: Prefs.screenUnknown
                onToggled: Prefs.screenUnknown = !Prefs.screenUnknown
            }
            FlatButton {
                id: msgNotifBtn
                x: 387; y: 246
                width: 111.5
                property string notice: ""
                text: "Notifications…"
                onClicked: App.openSettings("notifications")
            }
            Check {
                x: 204.5; y: 280
                text: "Filter spam"
                checked: Prefs.filterSpam
                onToggled: Prefs.filterSpam = !Prefs.filterSpam
            }

            // Application options
            Name { text: "Application:"; topY: 310 }
            Check {
                x: 204.5; y: 310
                text: "Summarize messages"
                checked: Prefs.summarizeMessages
                onToggled: Prefs.summarizeMessages = !Prefs.summarizeMessages
            }
            Check {
                x: 204.5; y: 340
                text: "Notify me about messages from unknown contacts"
                checked: Prefs.notifyUnknown
                onToggled: Prefs.notifyUnknown = !Prefs.notifyUnknown
            }
            Check {
                x: 204.5; y: 370
                text: "Notify me when my name is mentioned"
                checked: Prefs.notifyMentions
                onToggled: Prefs.notifyMentions = !Prefs.notifyMentions
            }
            Check {
                x: 204.5; y: 400
                text: "Conversation backgrounds"
                checked: Prefs.conversationBackgrounds
                onToggled: Prefs.conversationBackgrounds = !Prefs.conversationBackgrounds
            }
            Check {
                x: 204.5; y: 430
                text: "Auto-play message effects"
                checked: Prefs.autoPlayEffects
                onToggled: Prefs.autoPlayEffects = !Prefs.autoPlayEffects
            }
            Check {
                x: 204.5; y: 460
                text: "Play sound effects"
                checked: Prefs.playSoundEffects
                onToggled: Prefs.playSoundEffects = !Prefs.playSoundEffects
            }

            // Suggestions & Sound
            Name { text: "Suggestions:"; topY: 488 }
            FlatButton {
                x: 204.5; y: 484
                width: 80.5
                text: "Choose…"
                onClicked: {
                    Prefs.summarizeMessages = !Prefs.summarizeMessages;
                    msgNotifBtn.notice = Prefs.summarizeMessages
                        ? "Smart message summaries and contact suggestions enabled."
                        : "Smart message summaries and contact suggestions paused.";
                    msgNoticeTimer.restart();
                }
            }
            Name { text: "Message received sound:"; topY: 517.5 }
            Popup {
                x: 204.5; y: 513.5
                items: [
                    { text: "None", value: "none" },
                    { text: "Note", value: "note" },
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
                current: Prefs.receivedSound
                onChosen: (v) => {
                    Prefs.receivedSound = v;
                    App.playReceivedSound(v);
                }
            }

            // Text size 7-tick slider
            Name { text: "Text size:"; topY: 561 }
            Text {
                x: 204.5; y: 562
                text: "A"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Item {
                id: sizeSlider
                x: 224; y: 560
                width: 201; height: 22
                activeFocusOnTab: true
                Accessible.role: Accessible.Slider
                Accessible.name: "Text Size"
                Keys.onLeftPressed: Prefs.textSize = Math.max(0, Prefs.textSize - 1)
                Keys.onRightPressed: Prefs.textSize = Math.min(6, Prefs.textSize + 1)
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Home) { Prefs.textSize = 0; event.accepted = true; }
                    else if (event.key === Qt.Key_End) { Prefs.textSize = 6; event.accepted = true; }
                }
                Rectangle {
                    visible: sizeSlider.activeFocus && sizeSlider.focusReason === Qt.TabFocusReason
                    x: -3; y: -2; width: parent.width + 6; height: 20; radius: 10
                    color: "transparent"; border.width: 2; border.color: settings.accent
                }
                Rectangle {
                    y: 5
                    width: parent.width; height: 6; radius: 3
                    color: settings.sliderTrack
                }
                Rectangle {
                    y: 5
                    width: (Prefs.textSize / 6) * (sizeSlider.width - 20) + 10
                    height: 6; radius: 3
                    color: settings.looksActive ? settings.accent : settings.sliderFillInactive
                }
                Repeater {
                    model: 7
                    Rectangle {
                        required property int index
                        x: 10 + index * ((sizeSlider.width - 20) / 6) - 1
                        y: 16
                        width: 2; height: 2; radius: 1
                        color: settings.colors.label.tertiary
                    }
                }
                Rectangle {
                    x: (Prefs.textSize / 6) * (sizeSlider.width - width)
                    y: 0
                    width: 20; height: 16; radius: 8
                    color: "#ffffff"
                    border.width: 0.5
                    border.color: settings.dark ? "#40000000" : "#22000000"
                }
                MouseArea {
                    anchors.fill: parent
                    function pick(mx) {
                        const t = Math.max(0, Math.min(1, (mx - 10) / (sizeSlider.width - 20)));
                        Prefs.textSize = Math.round(t * 6);
                    }
                    onPressed: (m) => pick(m.x)
                    onPositionChanged: (m) => { if (pressed) pick(m.x); }
                }
            }
            Text {
                x: 431; y: 558
                text: "A"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 16
                renderType: Text.NativeRendering
            }

            // Footer buttons
            FlatButton {
                x: 319; y: 597
                width: 226.5
                text: "Learn More About Online Safety…"
                onClicked: {
                    msgNotifBtn.notice = "Ambrosia Messages connects over your local Mac Relay or configured endpoint; no message contents leave your devices.";
                    msgNoticeTimer.restart();
                }
            }
            Rectangle {
                x: 557.5; y: 597
                width: 24; height: 24; radius: 12
                color: msgHelpMa.pressed ? settings.btnPressed : settings.btnFace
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
                    id: msgHelpMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        msgNotifBtn.notice = msgNotifBtn.notice === ""
                            ? "Configure Messages appearance, sounds, and unknown sender screening. Changes apply immediately."
                            : "";
                        if (msgNotifBtn.notice !== "")
                            msgNoticeTimer.restart();
                    }
                }
            }
            Text {
                visible: msgNotifBtn.notice !== ""
                x: 20; y: 601
                width: 292
                elide: Text.ElideRight
                text: msgNotifBtn.notice
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Timer {
                id: msgNoticeTimer
                interval: 5000
                onTriggered: msgNotifBtn.notice = ""
            }
        }
    }

    Component {
        id: imessage
        Item {
            implicitHeight: 280

            Name { text: "Mac Relay:"; topY: 30 }
            Text {
                x: 204.5; y: 30
                text: MessagesClient.connected ? "Connected (" + MessagesClient.serverUrl + ")" : "Not Connected"
                textFormat: Text.PlainText
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            Check {
                x: 204.5; y: 66
                text: "Enable Messages in iCloud"
                checked: Prefs.enableMessagesInICloud
                onToggled: Prefs.enableMessagesInICloud = !Prefs.enableMessagesInICloud
            }
            Check {
                x: 204.5; y: 96
                text: "Send read receipts"
                checked: Prefs.sendReadReceipts
                onToggled: Prefs.sendReadReceipts = !Prefs.sendReadReceipts
            }
            FlatButton {
                x: 204.5; y: 134
                width: 112
                text: "Sync Now"
                onClicked: MessagesClient.refreshChats()
            }
            Rectangle {
                x: 20; y: 184
                width: 559.5; height: 1
                color: settings.sepColor
            }
            Text {
                x: 204.5; y: 202
                width: 360
                wrapMode: Text.WordWrap
                text: "Ambrosia Messages syncs iMessage, SMS, and tapbacks securely through your Mac's BlueBubbles relay over Tailscale."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
        }
    }

    Component {
        id: shared
        Item {
            implicitHeight: 330

            Text {
                x: 28; y: 28
                text: Prefs.automaticSharing ? "Automatic Sharing: ON" : "Automatic Sharing: OFF"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 600
                renderType: Text.NativeRendering
            }
            Text {
                x: 28; y: 52
                width: 430
                wrapMode: Text.WordWrap
                text: "Content shared in Messages can automatically appear in selected apps. When turned off, content that you pin will still appear in apps."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
            FlatButton {
                x: 485; y: 24
                width: 85
                text: Prefs.automaticSharing ? "Turn Off…" : "Turn On"
                onClicked: Prefs.automaticSharing = !Prefs.automaticSharing
            }
            Rectangle {
                x: 28; y: 100
                width: 542; height: 196
                radius: 8
                color: settings.dark ? "#282828" : "#f9f9f9"
                border.width: 1
                border.color: settings.sepColor
                Column {
                    x: 14; y: 12
                    spacing: 12
                    Check { text: "Photos"; enabled: Prefs.automaticSharing; checked: Prefs.sharePhotos; onToggled: Prefs.sharePhotos = !Prefs.sharePhotos }
                    Check { text: "Safari"; enabled: Prefs.automaticSharing; checked: Prefs.shareSafari; onToggled: Prefs.shareSafari = !Prefs.shareSafari }
                    Check { text: "Music"; enabled: Prefs.automaticSharing; checked: Prefs.shareMusic; onToggled: Prefs.shareMusic = !Prefs.shareMusic }
                    Check { text: "Podcasts"; enabled: Prefs.automaticSharing; checked: Prefs.sharePodcasts; onToggled: Prefs.sharePodcasts = !Prefs.sharePodcasts }
                    Check { text: "TV"; enabled: Prefs.automaticSharing; checked: Prefs.shareTv; onToggled: Prefs.shareTv = !Prefs.shareTv }
                    Check { text: "News"; enabled: Prefs.automaticSharing; checked: Prefs.shareNews; onToggled: Prefs.shareNews = !Prefs.shareNews }
                }
            }
        }
    }
}
