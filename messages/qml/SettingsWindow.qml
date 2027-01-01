import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Messages

// Messages Settings (Messages ▸ Settings…, ⌘,), calibrated to macOS 27.3 Golden Gate
// PreferencesWindow true-sRGB palette (598×641 pt General body, 3 tabs).
PreferencesWindow {
    id: settings
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    dark: App.dark
    forceActive: App.active
    wide: 598
    ground: dark ? "#292623" : "#ffffff"
    strip: dark ? "#312e2d" : "#ffffff"
    hairline: dark ? "#3a3837" : "#e8e8e8"
    tabs: [
        { title: qsTr("General"), glyph: "gear", page: general },
        { title: "iMessage", glyph: "bubble", page: imessage },
        { title: qsTr("Shared with You"), glyph: "people", page: shared },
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
        width: Math.min(implicitWidth, 186)
        anchors.left: parent.left
        anchors.leftMargin: 198.5 - width
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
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
        opacity: enabled ? 1 : 0.45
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
                Platform.MenuItem { text: qsTr("Undo"); enabled: ti.canUndo; onTriggered: { ti.undo(); ni.edited(ti.text); } }
                Platform.MenuItem { text: qsTr("Redo"); enabled: ti.canRedo; onTriggered: { ti.redo(); ni.edited(ti.text); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: ti.selectedText.length > 0; onTriggered: { ti.cut(); ni.edited(ti.text); } }
                Platform.MenuItem { text: qsTr("Copy"); enabled: ti.selectedText.length > 0; onTriggered: ti.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: ti.canPaste; onTriggered: { ti.paste(); ni.edited(ti.text); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: ti.text.length > 0; onTriggered: ti.selectAll() }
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
            Name { text: qsTr("Name:"); topY: 97 }
            NameInput {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 92
                value: Prefs.firstName
                onEdited: (t) => Prefs.firstName = t
            }
            NameInput {
                anchors.left: parent.left; anchors.leftMargin: 327.5; y: 92
                value: Prefs.lastName
                onEdited: (t) => Prefs.lastName = t
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 127
                text: qsTr("Share Name and Photo")
                checked: false
                enabled: false // Unavailable: Name and Photo sharing over relay is not implemented
            }
            Name { text: qsTr("Share Automatically:"); topY: 157; opacity: 0.45 }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 153
                items: [
                    { text: qsTr("Contacts Only"), value: "contacts" },
                    { text: qsTr("Always Ask"), value: "ask" },
                ]
                current: Prefs.shareAutomatically
                enabled: false // Unavailable: Name and Photo sharing over relay is not implemented
            }

            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 194.5
                width: 559.5; height: 1
                color: settings.sepColor
            }

            // Retention & Unknown Senders
            Name { text: qsTr("Keep messages:"); topY: 217 }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 213
                items: [
                    { text: qsTr("30 Days"), value: "30days" },
                    { text: qsTr("1 Year"), value: "1year" },
                    { text: qsTr("Forever"), value: "forever" },
                ]
                current: Prefs.keepMessages
                onChosen: (v) => Prefs.keepMessages = v
            }
            Name { text: qsTr("Unknown senders:"); topY: 250 }
            Check {
                id: screenUnknownChk
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 250
                text: qsTr("Screen unknown senders")
                checked: Prefs.screenUnknown
                onToggled: Prefs.screenUnknown = !Prefs.screenUnknown
            }
            FlatButton {
                id: msgNotifBtn
                anchors.left: parent.left
                anchors.leftMargin: Math.min(parent.width - width - 14, Math.max(387, 204.5 + screenUnknownChk.implicitWidth + 8))
                y: 246
                width: 111.5
                property string notice: ""
                text: qsTr("Notifications…")
                onClicked: App.openSettings("notifications")
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 280
                text: qsTr("Filter spam")
                checked: Prefs.filterSpam
                onToggled: Prefs.filterSpam = !Prefs.filterSpam
            }

            // Application options
            Name { text: qsTr("Application:"); topY: 310 }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 310
                text: qsTr("Summarize messages")
                checked: false
                enabled: false // Unavailable: message summarization is not implemented
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 340
                text: qsTr("Notify me about messages from unknown contacts")
                checked: Prefs.notifyUnknown
                onToggled: Prefs.notifyUnknown = !Prefs.notifyUnknown
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 370
                text: qsTr("Notify me when my name is mentioned")
                checked: Prefs.notifyMentions
                onToggled: Prefs.notifyMentions = !Prefs.notifyMentions
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 400
                text: qsTr("Conversation backgrounds")
                checked: Prefs.conversationBackgrounds
                onToggled: Prefs.conversationBackgrounds = !Prefs.conversationBackgrounds
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 430
                text: qsTr("Auto-play message effects")
                checked: false
                enabled: false // Unavailable: message bubble/screen effects playback is not implemented
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 460
                text: qsTr("Play sound effects")
                checked: Prefs.playSoundEffects
                onToggled: Prefs.playSoundEffects = !Prefs.playSoundEffects
            }

            // Suggestions & Sound
            Name { text: qsTr("Suggestions:"); topY: 488; opacity: 0.45 }
            FlatButton {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 484
                width: 80.5
                text: qsTr("Choose…")
                enabled: false // Unavailable: smart message suggestions are not implemented
                onClicked: {}
            }
            Name { text: qsTr("Message received sound:"); topY: 517.5 }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 513.5
                items: [
                    { text: qsTr("None"), value: "none" },
                    { text: qsTr("Note"), value: "note" },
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
            Name { text: qsTr("Text size:"); topY: 561 }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 562
                text: "A"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Item {
                id: sizeSlider
                anchors.left: parent.left; anchors.leftMargin: 224; y: 560
                width: 201; height: 22
                activeFocusOnTab: true
                Accessible.role: Accessible.Slider
                Accessible.name: qsTr("Text Size")
                Keys.onLeftPressed: Prefs.textSize = Math.max(0, Prefs.textSize - 1)
                Keys.onRightPressed: Prefs.textSize = Math.min(6, Prefs.textSize + 1)
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Home) { Prefs.textSize = 0; event.accepted = true; }
                    else if (event.key === Qt.Key_End) { Prefs.textSize = 6; event.accepted = true; }
                }
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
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
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 431; y: 558
                text: "A"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 16
                renderType: Text.NativeRendering
            }

            // Footer buttons
            FlatButton {
                anchors.right: parent.right; anchors.rightMargin: 52.5; y: 597
                width: 226.5
                text: qsTr("Learn More About Online Safety…")
                onClicked: {
                    msgNotifBtn.notice = qsTr("Ambrosia Messages connects over your local BlueBubbles relay or configured endpoint; no message contents leave your devices.");
                    msgNoticeTimer.restart();
                }
            }
            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 16.5; y: 597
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
                anchors.left: parent.left; anchors.leftMargin: 20; y: 601
                width: 292
                horizontalAlignment: Text.AlignLeft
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

            Name { text: qsTr("Relay Server:"); topY: 30 }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 30
                text: MessagesClient.connected ? qsTr("Connected (%1)").arg(MessagesClient.serverUrl) : qsTr("Not Connected")
                textFormat: Text.PlainText
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 66
                text: qsTr("Enable Messages in iCloud")
                checked: false
                enabled: false // Unavailable: Messages syncs via local BlueBubbles relay, not iCloud
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 96
                text: qsTr("Send read receipts")
                checked: false
                enabled: false // Unavailable: sending read receipts over relay is not implemented
            }
            FlatButton {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 134
                width: 112
                text: qsTr("Sync Now")
                onClicked: MessagesClient.refreshChats()
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 184
                width: 559.5; height: 1
                color: settings.sepColor
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 204.5; y: 202
                width: 360
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Ambrosia Messages syncs iMessage, SMS, and tapbacks securely through your BlueBubbles relay server over Tailscale.")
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
                anchors.left: parent.left; anchors.leftMargin: 28; y: 28
                text: qsTr("Automatic Sharing: Not available")
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 600
                renderType: Text.NativeRendering
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 52
                width: 430
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Shared with You cross-app syndication is not implemented on Ambrosia.")
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
            FlatButton {
                anchors.right: parent.right; anchors.rightMargin: 28; y: 24
                width: 85
                text: qsTr("Turn On")
                enabled: false // Unavailable: Shared with You cross-app syndication is not implemented
                onClicked: {}
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 100
                width: 542; height: 196
                radius: 8
                color: settings.dark ? "#282828" : "#f9f9f9"
                border.width: 1
                border.color: settings.sepColor
                Column {
                    anchors.left: parent.left; anchors.leftMargin: 14; y: 12
                    spacing: 12
                    Check { text: qsTr("Photos"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                    Check { text: qsTr("Safari"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                    Check { text: qsTr("Music"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                    Check { text: qsTr("Podcasts"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                    Check { text: qsTr("TV"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                    Check { text: qsTr("News"); checked: false; enabled: false } // Unavailable: Shared with You not implemented
                }
            }
        }
    }
}
