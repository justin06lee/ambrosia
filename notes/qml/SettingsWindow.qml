import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Notes

// Notes' Settings, from the Notes menu or ⌘,: macOS 27.3 Golden Gate Notes Settings
// (548×689 Dark / 548×665 Light — "Use dark backgrounds for note content" shows
// only in Dark mode), with 371 pt pop-ups at x = 157, Notes' amber checkboxes
// (#fcba30 / #f7b526, black checkmark) & text-size slider, locked notes controls,
// and bottom-right Help circle.
PreferencesWindow {
    id: settings

    wide: 548
    title: qsTr("Notes Settings")
    hairline: dark ? "#3a3837" : "#e8e8e8"
    readonly property color ruleColor: dark ? "#474643" : "#e8e8e8"
    readonly property color ctrlFill: dark ? "#383737" : "#efefef"
    readonly property color offFill: dark ? "#3c3b3a" : "#e9e9e9"
    readonly property color amber: dark ? "#fcba30" : "#f7b526"
    readonly property real darkExtra: dark ? 24 : 0
    tabs: [{ title: qsTr("General"), glyph: "gear", page: general }]

    // A row's name, ending where the controls begin, its middle at `mid`.
    component Name: Text {
        property real mid
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: 137
        y: mid - height / 2
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: Theme.axesFor(13, settings.dark)
        renderType: Text.NativeRendering
    }
    component Hint: Text {
        anchors.left: parent.left
        anchors.leftMargin: 177
        width: 350
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        color: settings.colors.label.secondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: Theme.axesFor(11, settings.dark)
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 632.5 + settings.darkExtra

            Name { text: qsTr("Sort notes by:"); mid: 27 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 14.5; width: 371
                dark: settings.dark
                color: settings.ctrlFill
                items: [{ text: qsTr("Date Edited"), value: "edited" }, { text: qsTr("Date Created"), value: "created" }, { text: qsTr("Title"), value: "title" }]
                current: Prefs.sortBy
                onChosen: (value) => Prefs.sortBy = value
            }

            Name { text: qsTr("New notes start with:"); mid: 58 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 45.5; width: 371
                dark: settings.dark
                color: settings.ctrlFill
                items: [{ text: qsTr("Title"), value: "title" }, { text: qsTr("Heading"), value: "heading" }, { text: qsTr("Subheading"), value: "subheading" }, { text: qsTr("Body"), value: "body" }]
                current: Prefs.firstLine
                onChosen: (value) => Prefs.firstLine = value
            }

            Name { text: qsTr("Default account:"); mid: 89; opacity: 0.5 }
            // Unavailable: Notes stores locally and iCloud Notes sync is read-only.
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 76.5; width: 371
                dark: settings.dark
                color: settings.ctrlFill
                items: [{ text: qsTr("On This Computer"), value: "local" }]
                current: "local"
                enabled: false // Unavailable: local storage only; iCloud Notes sync is read-only
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 163; y: 109
                width: 360
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Not available. Notes are stored locally; iCloud sync is read-only.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: Theme.axesFor(11, settings.dark)
                renderType: Text.NativeRendering
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 137.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Group notes by date")
                checked: Prefs.grouped
                enabled: Prefs.sortBy !== "title"
                onToggled: Prefs.grouped = !Prefs.grouped
            }
            Hint {
                y: 158
                text: qsTr("When sorted by Date Edited or Date Created, group notes by date.")
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 191.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Always resume to last Quick Note")
                checked: Prefs.resumeQuickNote
                onToggled: Prefs.resumeQuickNote = !Prefs.resumeQuickNote
            }
            Hint {
                y: 212
                text: qsTr("When invoking Quick Note using a hot corner or keyboard shortcut, resume to last Quick Note instead of creating a new one.")
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 259.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Automatically sort checked items")
                checked: Prefs.sortCheckedItems
                onToggled: Prefs.sortCheckedItems = !Prefs.sortCheckedItems
            }
            Hint {
                y: 280
                text: qsTr("Automatically move checklist items to the bottom of the list as they are checked.")
            }

            // Unavailable: shared notes and mention notifications are not supported.
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 327.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Allow mention notifications")
                checked: false
                enabled: false // Unavailable: no shared-note mention notifications backend
            }
            Hint {
                y: 348
                opacity: 0.65
                text: qsTr("Not available. Shared notes and mention notifications are not supported.")
            }

            // Unavailable: local storage is always active and cannot be turned off.
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 158; y: 395.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Enable the On My Computer account")
                checked: true
                enabled: false // Unavailable: local storage is always active
            }
            Hint {
                anchors.leftMargin: 178; y: 416
                opacity: 0.65
                text: qsTr("Notes are always stored on this computer and cannot be disabled.")
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 459; height: 1; color: settings.ruleColor }

            Name { text: qsTr("Default text size:"); mid: 498 }
            Item {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 468.5; width: 371; height: 42
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 1.5; y: 8
                    text: "A"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont; font.pixelSize: 10
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.right: parent.right; anchors.rightMargin: 2.5; y: 0
                    text: "A"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont; font.pixelSize: 20
                    renderType: Text.NativeRendering
                }
                // 5-step Default text size slider (x = 157..528, w = 371, track y = 497.5..503.5).
                Item {
                    id: sizeSlider
                    anchors.left: parent.left; anchors.right: parent.right; y: 24; height: 16
                activeFocusOnTab: true
                Accessible.role: Accessible.Slider
                Accessible.name: qsTr("Default text size")
                Keys.onLeftPressed: Prefs.textSizeStep = Math.max(0, Prefs.textSizeStep - 1)
                Keys.onRightPressed: Prefs.textSizeStep = Math.min(4, Prefs.textSizeStep + 1)
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Home) { Prefs.textSizeStep = 0; event.accepted = true; }
                    else if (event.key === Qt.Key_End) { Prefs.textSizeStep = 4; event.accepted = true; }
                }
                readonly property real frac: Math.max(0, Math.min(1, Prefs.textSizeStep / 4))
                Rectangle {
                    visible: sizeSlider.activeFocus && sizeSlider.focusReason === Qt.TabFocusReason
                    anchors.fill: parent; anchors.leftMargin: -3; anchors.rightMargin: -3; anchors.topMargin: -2; anchors.bottomMargin: -2; radius: 10
                    color: "transparent"; border.width: 2; border.color: settings.amber
                }
                Rectangle {
                    y: 5; width: parent.width; height: 6; radius: 3
                    color: settings.offFill
                }
                Rectangle {
                    y: 5; width: Math.max(6, sizeSlider.frac * (parent.width - 20) + 10); height: 6; radius: 3
                    color: settings.amber
                }
                Repeater {
                    model: 5
                    Rectangle {
                        required property int index
                        x: index * (sizeSlider.width - 20) / 4 + 9
                        y: 14
                        width: 2; height: 2; radius: 1
                        color: settings.dark ? "#595858" : "#d1d1d1"
                    }
                }
                Rectangle {
                    id: sizeThumb
                    x: Math.round(sizeSlider.frac * (sizeSlider.width - 20))
                    y: 0; width: 20; height: 16; radius: 8
                    color: "#ffffff"
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: settings.dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(0, 0, 0, 0.14)
                        shadowBlur: 0.30
                        shadowHorizontalOffset: 0
                        shadowVerticalOffset: 1.0
                        paddingRect: Qt.rect(4, 4, 4, 6)
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    function pick(mx) {
                        const s = Math.round(Math.max(0, Math.min(1, (mx - 10) / (sizeSlider.width - 20))) * 4);
                        Prefs.textSizeStep = s;
                    }
                    onPressed: (m) => pick(m.x)
                    onPositionChanged: (m) => { if (pressed) pick(m.x); }
                }
                }
                }
            }

            PrefCheck {
                visible: settings.dark
                anchors.left: parent.left; anchors.leftMargin: 158; y: 520.5
                dark: settings.dark
                offFill: settings.offFill
                front: settings.looksActive
                accent: settings.amber
                checkInk: "#000000"
                text: qsTr("Use dark backgrounds for note content")
                checked: Prefs.darkBackgrounds
                onToggled: Prefs.darkBackgrounds = !Prefs.darkBackgrounds
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 528 + settings.darkExtra; height: 1; color: settings.ruleColor }

            Name { text: qsTr("Locked notes:"); mid: 558.5 + settings.darkExtra; opacity: 0.5 }
            // Unavailable: lockNote always uses a custom per-note ChaCha20-Poly1305 password, never login password.
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 157; y: 546.5 + settings.darkExtra; width: 371
                dark: settings.dark
                color: settings.ctrlFill
                items: [{ text: qsTr("Use Custom Password"), value: "custom" }]
                current: "custom"
                enabled: false // Unavailable: login-password locking is not implemented
            }

            Rectangle {
                id: changePwBtn
                anchors.left: parent.left; anchors.leftMargin: 157; y: 578.5 + settings.darkExtra
                width: 143; height: 24; radius: 6
                property string notice: ""
                color: changePwMa.pressed ? (settings.dark ? "#4b4947" : "#dcdcdc") : settings.ctrlFill
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: -1
                    text: qsTr("Change Password…")
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: changePwMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        changePwBtn.notice = "Use File ▸ Lock Note (or Remove Lock) on any note to set or change its ChaCha20-Poly1305 password.";
                        notesNoticeTimer.restart();
                    }
                }
            }

            PrefHelpButton {
                id: helpBtn
                anchors.right: parent.right; anchors.rightMargin: 20; y: 578.5 + settings.darkExtra
                dark: settings.dark
                face: settings.ctrlFill
                helpTitle: qsTr("Notes Help")
                onClicked: {
                    changePwBtn.notice = changePwBtn.notice === ""
                        ? "Notes are stored as Markdown files in ~/.local/share/ambrosia/notes. Changes here apply immediately."
                        : "";
                    if (changePwBtn.notice !== "")
                        notesNoticeTimer.restart();
                }
            }

            Text {
                visible: changePwBtn.notice !== ""
                anchors.left: parent.left; anchors.leftMargin: 157; y: 608 + settings.darkExtra
                width: 371
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: changePwBtn.notice
                color: settings.colors.label.secondary
                font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            Timer {
                id: notesNoticeTimer
                interval: 5500
                onTriggered: changePwBtn.notice = ""
            }
        }
    }
}
