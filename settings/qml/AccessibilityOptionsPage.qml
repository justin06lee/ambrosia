import QtQuick
import Ambrosia
import Settings

// One of Accessibility's pages (the window's anchor says which): Zoom,
// Display, Motion, Audio, Keyboard or Pointer Control, each with the rows
// of the Mac's page that KWin or KDE's settings act on.
Page {
    id: page

    readonly property string kind: settings.anchor
    property int screenFlashCount: 0
    function triggerScreenFlash() {
        screenFlashCount += 1;
        screenFlashOverlay.opacity = 0.65;
        screenFlashTimer.restart();
    }

    Component.onCompleted: Access.read()

    // Zoom
    Box {
        visible: page.kind === "zoom"
        Item {
            width: parent.width
            height: 80
            Column {
                x: Look.boxPadding
                y: 10
                width: zoomKeySwitch.x - x - 12
                spacing: 2
                Label { text: qsTr("Use keyboard shortcuts to zoom") }
                Label {
                    width: parent.width
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: Access.zoomInKeys !== "" && Access.zoomOutKeys !== ""
                        ? qsTr("Toggle zoom: ⌥⌘8\nZoom in: %1\nZoom out: %2").arg(Access.zoomInKeys).arg(Access.zoomOutKeys)
                        : qsTr("Toggle zoom: ⌥⌘8\nZoom in: ⌥⌘=\nZoom out: ⌥⌘-")
                }
            }
            Switch {
                id: zoomKeySwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Access.zoom
                onToggled: Access.zoom = !checked
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: trackpadZoomSwitch.x - x - 12
                spacing: 2
                Label { text: qsTr("Use trackpad gesture to zoom") }
                Label {
                    width: parent.width
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Double-tap three fingers to toggle zoom\nDouble-tap three fingers and drag to change zoom")
                }
            }
            Switch {
                id: trackpadZoomSwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Preferences.all.zoomTrackpadGesture ?? false
                onToggled: Preferences.set("zoomTrackpadGesture", !checked)
            }
        }
        Item {
            width: parent.width
            height: 37
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Use scroll gesture with modifier keys to zoom")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.zoomScrollGesture ?? false
                onToggled: Preferences.set("zoomScrollGesture", !checked)
            }
        }
        Item {
            width: parent.width
            height: 43
            Label {
                x: Look.boxPadding
                y: 11.5
                text: qsTr("Modifier key for scroll gesture")
            }
            Rectangle {
                id: zoomModCombo
                readonly property var modItems: [
                    { text: qsTr("⌃ Control"), value: "control" },
                    { text: qsTr("⌥ Option"), value: "option" },
                    { text: qsTr("⌘ Command"), value: "command" },
                ]
                readonly property string currentVal: Preferences.all.zoomScrollModifier ?? "control"
                readonly property string currentText: {
                    for (let i = 0; i < modItems.length; i++)
                        if (modItems[i].value === currentVal)
                            return modItems[i].text;
                    return modItems[0].text;
                }
                x: parent.width - 9.5 - width
                y: 8
                width: 152
                height: 24
                radius: 6
                activeFocusOnTab: true
                Accessible.role: Accessible.ComboBox
                Accessible.name: qsTr("Modifier key for scroll gesture: ") + zoomModCombo.currentText
                Keys.onSpacePressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onReturnPressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onEnterPressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onDownPressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                color: Look.dark ? "#1a1919" : "#fefefe"
                border.width: zoomModCombo.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
                border.color: zoomModCombo.activeFocus ? Look.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#3a3938" : "#e7e7e7"))
                Label {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: zoomModCombo.currentText
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 18
                    radius: 4.5
                    color: Look.dark ? "#313030" : "#eeeeee"
                    Glyph {
                        anchors.centerIn: parent
                        name: "chevronDown"
                        size: 10
                        color: Theme.color.label.primary
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: zoomModMenu.openUnder(zoomModCombo)
                }
                PopupMenu {
                    id: zoomModMenu
                    items: zoomModCombo.modItems
                    onChosen: (v) => {
                        Preferences.set("zoomScrollModifier", v);
                        Access.scrollZoomModifier = v;
                    }
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Zoom style")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                PopUpButton {
                    items: [
                        { text: qsTr("Full Screen"), value: "full" },
                        { text: qsTr("Picture-in-Picture"), value: "lens" },
                    ]
                    current: Access.zoomStyle
                    onChosen: (value) => Access.zoomStyle = value
                }
                PushButton {
                    text: qsTr("Choose Display…")
                    onClicked: page.settings.choose("displays")
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Advanced…")
                onClicked: zoomAdvSheet.open = true
            }
        }
    }
    Item {
        visible: page.kind === "zoom"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    // Display
    Box {
        visible: page.kind === "display"
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Invert colors")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.invertColors ?? Access.invertColors
                onToggled: {
                    const next = !checked;
                    Preferences.set("invertColors", next);
                    Access.invertColors = next;
                }
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Invert colors mode")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14
                RadioRow {
                    text: qsTr("Smart")
                    enabled: Preferences.all.invertColors ?? false
                    checked: (Preferences.all.invertColorsMode ?? "smart") === "smart"
                    onClicked: Preferences.set("invertColorsMode", "smart")
                }
                RadioRow {
                    text: qsTr("Classic")
                    enabled: Preferences.all.invertColors ?? false
                    checked: (Preferences.all.invertColorsMode ?? "smart") === "classic"
                    onClicked: Preferences.set("invertColorsMode", "classic")
                }
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Increase contrast")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.increaseContrast ?? false
                onToggled: Preferences.set("increaseContrast", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reduce transparency")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.reduceTransparency ?? false
                onToggled: Preferences.set("reduceTransparency", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show borders")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.showBorders ?? false
                onToggled: Preferences.set("showBorders", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Differentiate without color")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.differentiateWithoutColor ?? false
                onToggled: Preferences.set("differentiateWithoutColor", !checked)
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: dimFlashSwitch.x - x - 14
                spacing: 2
                Label { text: qsTr("Dim flashing lights") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Video content that depicts repeated flashing or strobing lights will be automatically dimmed.")
                }
            }
            Switch {
                id: dimFlashSwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Preferences.all.dimFlashingLights ?? false
                onToggled: Preferences.set("dimFlashingLights", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show window title icons")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.showWindowTitleIcons ?? false
                onToggled: Preferences.set("showWindowTitleIcons", !checked)
            }
        }
        Item {
            width: parent.width
            height: 50
            Label {
                x: Look.boxPadding
                y: 10
                text: qsTr("Display contrast")
            }
            Slider {
                x: parent.width - Look.boxPadding - width
                y: 7
                trackWidth: 243
                ticks: 5
                captions: [qsTr("Normal"), qsTr("Maximum")]
                value: Preferences.all.displayContrast ?? 0
                onMoved: (v) => Preferences.set("displayContrast", v)
            }
        }
    }
    SectionHeading {
        visible: page.kind === "display"
        text: qsTr("Text")
    }
    Box {
        visible: page.kind === "display"
        Item {
            id: textSizeRow
            width: parent.width
            height: 66
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Text size: ") + (Preferences.all.textSize ?? qsTr("Default"))
            Keys.onSpacePressed: (event) => { textSizeSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { textSizeSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { textSizeSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: textSizeRow.activeFocus
                anchors.fill: parent
                anchors.margins: 2
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Look.focusRing
            }
            Column {
                x: Look.boxPadding
                y: 10
                width: textSizeRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Text size") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Set your preferred reading size for supported apps and system features.")
                }
            }
            Row {
                id: textSizeRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Preferences.all.textSize ?? qsTr("Default")
                }
                Glyph {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 11
                    color: Theme.color.label.tertiary
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: textSizeSheet.open = true
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: menuSizeRadios.x - x - 12
                spacing: 2
                Label { text: qsTr("Menu bar size") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Some apps or system features may need a log out for the changes to menu bar font size to take effect.")
                }
            }
            Row {
                id: menuSizeRadios
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 7
                spacing: 14
                RadioRow {
                    text: qsTr("Default")
                    checked: (Preferences.all.menuBarSize ?? "default") === "default"
                    onClicked: Preferences.set("menuBarSize", "default")
                }
                RadioRow {
                    text: qsTr("Large")
                    checked: (Preferences.all.menuBarSize ?? "default") === "large"
                    onClicked: Preferences.set("menuBarSize", "large")
                }
            }
        }
    }
    SectionHeading {
        visible: page.kind === "display"
        text: qsTr("Pointer")
    }
    Box {
        visible: page.kind === "display"
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Shake mouse pointer to locate")
            description: qsTr("Quickly move the mouse pointer back and forth to make it bigger.")
            Switch {
                checked: Access.shakeToLocate
                onToggled: Access.shakeToLocate = !checked
            }
        }
        FormRow {
            firstLine: Look.sliderKnobHeight
            label: qsTr("Pointer size")
            Slider {
                trackWidth: 244
                ticks: 5
                snaps: true
                captions: [qsTr("Normal"), qsTr("Large")]
                value: Access.pointerSize
                onMoved: (value) => Access.pointerSize = value
            }
        }
    }
    SectionHeading {
        visible: page.kind === "display"
        text: qsTr("Color Filters")
    }
    Box {
        visible: page.kind === "display"
        FormRow {
            label: qsTr("Color filters")
            Switch {
                checked: Access.colorFilters
                onToggled: Access.colorFilters = !checked
            }
        }
        FormRow {
            label: qsTr("Filter type")
            PopUpButton {
                items: [
                    { text: qsTr("Red/Green filter (Protanopia)"), value: 0 },
                    { text: qsTr("Green/Red filter (Deuteranopia)"), value: 1 },
                    { text: qsTr("Blue/Yellow filter (Tritanopia)"), value: 2 },
                ]
                current: Access.colorFilter
                onChosen: (value) => Access.colorFilter = value
            }
        }
    }
    Item {
        visible: page.kind === "display"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    // Motion
    Box {
        visible: page.kind === "motion"
        Item {
            width: parent.width
            height: 37
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reduce motion")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.reduceMotion
                onToggled: {
                    const next = !checked;
                    Access.reduceMotion = next;
                    Preferences.set("reduceMotion", next);
                }
            }
        }
        Item {
            width: parent.width
            height: 36
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Auto-play animated images")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.autoPlayAnimatedImages ?? true
                onToggled: Preferences.set("autoPlayAnimatedImages", !checked)
            }
        }
        Item {
            width: parent.width
            height: 37
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Prefer non-blinking cursor")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.steadyCursor
                onToggled: Access.steadyCursor = !checked
            }
        }
    }
    Item {
        visible: page.kind === "motion"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    // Audio
    Box {
        visible: page.kind === "audio"
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Flash the screen when an alert sound occurs")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.flashScreen
                onToggled: Access.flashScreen = !checked
            }
        }
        Item {
            width: parent.width
            height: 38
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Preview alert screen flash")
            }
            PushButton {
                objectName: "a11yTestScreenFlashBtn"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Test Screen Flash…")
                onClicked: flashTestSheet.open = true
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Play stereo audio as mono")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.monoAudio ?? Access.monoAudio
                onToggled: {
                    const next = !checked;
                    Preferences.set("monoAudio", next);
                    Access.monoAudio = next;
                }
            }
        }
    }
    SectionHeading {
        visible: page.kind === "audio"
        text: qsTr("Background Sounds")
    }
    Box {
        visible: page.kind === "audio"
        Item {
            width: parent.width
            height: 94
            Column {
                x: Look.boxPadding
                y: 10
                width: bgSoundSwitch.x - x - 14
                spacing: 2
                Label { text: qsTr("Background sounds") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    textFormat: Text.RichText
                    text: qsTr("Plays background sounds to mask unwanted environmental noise. These sounds can minimize distractions, increase sense of focus, and help you cope with symptoms related to tinnitus.")
                        + "<br><a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("Learn more…") + "</a>"
                    onLinkActivated: if (page.settings && page.settings.showHelp) page.settings.showHelp("accessibility:audio")
                }
            }
            Switch {
                id: bgSoundSwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Preferences.all.bgSoundsEnabled ?? false
                onToggled: Preferences.set("bgSoundsEnabled", !checked)
            }
        }
        Item {
            width: parent.width
            height: 40
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Background sound")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Preferences.all.bgSoundKind ?? qsTr("Rain")
                }
                PushButton {
                    text: qsTr("Choose…")
                    onClicked: bgSoundSheet.open = true
                }
            }
        }
        Item {
            width: parent.width
            height: 38.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Background sounds volume")
            }
            Slider {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                trackWidth: 201
                endPad: 4
                minGlyph: "volumeLow"
                maxGlyph: "volumeHigh"
                value: Preferences.all.bgSoundVolume ?? 0.60
                onMoved: (v) => Preferences.set("bgSoundVolume", v)
            }
        }
        Item {
            width: parent.width
            height: 52
            Column {
                x: Look.boxPadding
                y: 10
                spacing: 2
                Label { text: qsTr("Equalizer") }
                Label {
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Personalize your listening experience to minimize distractions.")
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 7
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Preferences.all.bgSoundEq ?? qsTr("Off")
                }
                PushButton {
                    text: qsTr("Choose…")
                    onClicked: bgSoundSheet.open = true
                }
            }
        }
        Item {
            width: parent.width
            height: 40
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Timer")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: Preferences.all.bgSoundTimer ?? qsTr("Off")
                }
                PushButton {
                    text: qsTr("Choose…")
                    onClicked: bgSoundSheet.open = true
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: bgIdleSwitch.x - x - 14
                spacing: 2
                Label { text: qsTr("Turn off background sounds when your computer is not in use") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Turn off background sounds automatically with lock screen and screen saver modes.")
                }
            }
            Switch {
                id: bgIdleSwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Preferences.all.bgSoundOffWhenIdle ?? false
                onToggled: Preferences.set("bgSoundOffWhenIdle", !checked)
            }
        }
    }
    Box {
        visible: page.kind === "audio"
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                y: 10
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("System volume can be adjusted in Sound settings.")
            }
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Sound Settings…")
                onClicked: page.settings.choose("sound")
            }
        }
    }
    SectionHeading {
        visible: page.kind === "audio"
        text: qsTr("Headphone Accommodations")
    }
    Box {
        visible: page.kind === "audio"
        Item {
            width: parent.width
            height: 54
            Column {
                x: Look.boxPadding
                y: 10
                width: hpAccommSwitch.x - x - 14
                spacing: 2
                Label { text: qsTr("Headphone Accommodations") }
                Label {
                    width: parent.width
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Customize audio for supported headphones.")
                }
            }
            Switch {
                id: hpAccommSwitch
                x: parent.width - Look.boxPadding - width
                y: 11
                checked: Preferences.all.headphoneAccommodations ?? false
                onToggled: Preferences.set("headphoneAccommodations", !checked)
            }
        }
    }
    Item {
        visible: page.kind === "audio"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    // Keyboard
    Box {
        visible: page.kind === "keyboard"
        Item {
            width: parent.width
            height: 183
            Column {
                x: Look.boxPadding
                y: 10
                width: fkaRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Full Keyboard Access") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Full Keyboard Access allows the computer to be controlled with a keyboard. Use keyboard shortcuts to navigate through all controls and perform actions.")
                }
                Item { width: 1; height: 2 }
                Label {
                    width: parent.width
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 13.5
                    text: qsTr("• To show help: Tab H\n• To move forward: Tab\n• To move backward: ⇧ Tab\n• To activate: Space\n• To move inside groups: ↑, ↓, ←, and →\n• To move to next item: ⌃ Tab\n• To move to previous item: ⌃ ⇧ Tab")
                }
            }
            Row {
                id: fkaRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Preferences.all.fullKeyboardAccess ?? false
                    onToggled: Preferences.set("fullKeyboardAccess", !checked)
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { kbOptionsSheet.heading = qsTr("Full Keyboard Access"); kbOptionsSheet.open = true }
                }
            }
        }
        Item {
            width: parent.width
            height: 48
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: kbSettingsBtn.x - x - 14
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("Additional keyboard shortcuts can be set in Keyboard settings.")
            }
            PushButton {
                id: kbSettingsBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Keyboard Settings…")
                onClicked: page.settings.choose("keyboard")
            }
        }
    }
    Box {
        visible: page.kind === "keyboard"
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: stickyRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Sticky Keys") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Sticky Keys allows modifier keys to be set without having to hold the key down.")
                }
            }
            Row {
                id: stickyRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Access.stickyKeys
                    onToggled: Access.stickyKeys = !checked
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { kbOptionsSheet.heading = qsTr("Sticky Keys"); kbOptionsSheet.open = true }
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: slowRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Slow Keys") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Slow Keys adjusts the amount of time between when a key is pressed and when it is activated.")
                }
            }
            Row {
                id: slowRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Access.slowKeys
                    onToggled: Access.slowKeys = !checked
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { kbOptionsSheet.heading = qsTr("Slow Keys"); kbOptionsSheet.open = true }
                }
            }
        }
    }
    Box {
        visible: page.kind === "keyboard"
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: a11yKbRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Accessibility Keyboard") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("The Accessibility Keyboard lets you type and interact with Ambrosia without using a hardware keyboard.")
                }
            }
            Row {
                id: a11yKbRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Preferences.all.accessibilityKeyboard ?? false
                    onToggled: Preferences.set("accessibilityKeyboard", !checked)
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { kbOptionsSheet.heading = qsTr("Accessibility Keyboard"); kbOptionsSheet.open = true }
                }
            }
        }
        Item {
            width: parent.width
            height: 48
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: panelEditorBtn.x - x - 14
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("The Panel Editor allows you to customize the panels shown by Accessibility Keyboard.")
            }
            PushButton {
                id: panelEditorBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Panel Editor…")
                onClicked: { kbOptionsSheet.heading = qsTr("Panel Editor"); kbOptionsSheet.open = true }
            }
        }
    }
    Item {
        visible: page.kind === "keyboard"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    // Pointer Control
    SectionHeading {
        visible: page.kind === "pointer"
        first: true
        text: qsTr("Mouse & Trackpad")
    }
    Box {
        visible: page.kind === "pointer"
        Item {
            width: parent.width
            height: 39.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Double-click speed")
            }
            Slider {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                trackWidth: 188
                ticks: 11
                minGlyph: "tortoise"
                maxGlyph: "hare"
                minSize: 18
                maxSize: 18
                lead: 24
                maxGap: 6
                endPad: 4.5
                value: Preferences.all.a11yDoubleClickSpeed ?? 0.81
                onMoved: (v) => {
                    Preferences.set("a11yDoubleClickSpeed", v);
                    Access.doubleClickSpeed = v;
                }
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spring-loading")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.springLoading ?? true
                onToggled: Preferences.set("springLoading", !checked)
            }
        }
        Item {
            width: parent.width
            height: 39
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spring-loading speed")
            }
            Slider {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                trackWidth: 188
                ticks: 5
                minGlyph: "tortoise"
                maxGlyph: "hare"
                minSize: 18
                maxSize: 18
                lead: 24
                maxGap: 6
                endPad: 4.5
                value: Preferences.all.springLoadingSpeed ?? 0.50
                onMoved: (v) => Preferences.set("springLoadingSpeed", v)
            }
        }
    }
    Item {
        visible: page.kind === "pointer"
        width: Look.boxWidth
        height: 24
        PushButton {
            anchors.right: parent.right
            y: 0
            onWindow: true
            text: qsTr("Mouse Options…")
            onClicked: page.settings.choose("mouse")
        }
    }
    SectionHeading {
        visible: page.kind === "pointer"
        text: qsTr("Alternate Control Methods")
    }
    Box {
        visible: page.kind === "pointer"
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: mouseKeysRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Mouse Keys") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Allows the pointer to be controlled using the keyboard keys or number pad.")
                }
            }
            Row {
                id: mouseKeysRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Access.mouseKeys
                    onToggled: Access.mouseKeys = !checked
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { pointerOptionsSheet.heading = qsTr("Mouse Keys"); pointerOptionsSheet.open = true }
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: altPtrRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Alternate pointer actions") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Allows a switch or facial expression to be used in place of mouse buttons or pointer actions like left-click and right-click.")
                }
            }
            Row {
                id: altPtrRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Preferences.all.alternatePointerActions ?? false
                    onToggled: Preferences.set("alternatePointerActions", !checked)
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { pointerOptionsSheet.heading = qsTr("Alternate Pointer Actions"); pointerOptionsSheet.open = true }
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10
                width: headPtrRight.x - x - 14
                spacing: 2
                Label { text: qsTr("Head pointer") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Allows the pointer to be controlled using the movement of your head captured by a camera; requires an available camera.")
                }
            }
            Row {
                id: headPtrRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Preferences.all.headPointer ?? false
                    onToggled: Preferences.set("headPointer", !checked)
                }
                InfoButton {
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { pointerOptionsSheet.heading = qsTr("Head Pointer"); pointerOptionsSheet.open = true }
                }
            }
        }
    }
    // The Mac keeps these in a Trackpad Options… sheet; here they are rows.
    // Three-finger drag is left out: libinput has no such gesture.
    Box {
        visible: page.kind === "pointer" && Trackpad.available && Trackpad.canTap
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Use trackpad for dragging")
            description: qsTr("Tap, then touch again and move to drag. Needs Tap to click, in Trackpad.")
            Switch {
                checked: Trackpad.dragging !== "off"
                onToggled: Trackpad.dragging = checked ? "off" : "tap"
            }
        }
        FormRow {
            visible: Trackpad.dragging !== "off"
            label: qsTr("Dragging style")
            PopUpButton {
                items: [
                    { text: qsTr("Without Drag Lock"), value: "tap" },
                    { text: qsTr("With Drag Lock"), value: "lock" },
                ]
                current: Trackpad.dragging
                onChosen: (value) => Trackpad.dragging = value
            }
        }
    }
    Item {
        visible: page.kind === "pointer"
        width: Look.boxWidth
        height: Look.help + 10
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    Sheet {
        id: zoomAdvSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Zoom Options")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Smooth images")
                Switch {
                    checked: Preferences.all.zoomSmoothImages ?? Access.zoomSmoothImages
                    onToggled: {
                        const next = !checked;
                        Preferences.set("zoomSmoothImages", next);
                        Access.zoomSmoothImages = next;
                    }
                }
            }
            FormRow {
                label: qsTr("Zoom follows keyboard focus")
                Switch {
                    checked: Preferences.all.zoomFollowFocus ?? Access.zoomFollowFocus
                    onToggled: {
                        const next = !checked;
                        Preferences.set("zoomFollowFocus", next);
                        Access.zoomFollowFocus = next;
                    }
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: zoomAdvSheet.accepted()
            }
        ]
    }

    Sheet {
        id: bgSoundSheet
        settings: page.settings
        sheetWidth: 400
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Background Sounds")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Sound")
                PopUpButton {
                    items: [
                        { text: qsTr("Rain"), value: "Rain" },
                        { text: qsTr("Ocean"), value: "Ocean" },
                        { text: qsTr("Stream"), value: "Stream" },
                        { text: qsTr("Fire"), value: "Fire" },
                        { text: qsTr("Night"), value: "Night" },
                        { text: qsTr("Balanced Noise"), value: "Balanced Noise" },
                        { text: qsTr("Bright Noise"), value: "Bright Noise" },
                        { text: qsTr("Dark Noise"), value: "Dark Noise" },
                    ]
                    current: Preferences.all.bgSoundKind ?? "Rain"
                    onChosen: (v) => Preferences.set("bgSoundKind", v)
                }
            }
            FormRow {
                label: qsTr("Equalizer")
                PopUpButton {
                    items: [
                        { text: qsTr("Off"), value: "Off" },
                        { text: qsTr("Balanced"), value: "Balanced" },
                        { text: qsTr("Warm"), value: "Warm" },
                        { text: qsTr("Soft"), value: "Soft" },
                        { text: qsTr("Crisp"), value: "Crisp" },
                    ]
                    current: Preferences.all.bgSoundEq ?? "Off"
                    onChosen: (v) => Preferences.set("bgSoundEq", v)
                }
            }
            FormRow {
                label: qsTr("Timer")
                PopUpButton {
                    items: [
                        { text: qsTr("Off"), value: "Off" },
                        { text: qsTr("15 minutes"), value: "15 minutes" },
                        { text: qsTr("30 minutes"), value: "30 minutes" },
                        { text: qsTr("1 hour"), value: "1 hour" },
                        { text: qsTr("2 hours"), value: "2 hours" },
                    ]
                    current: Preferences.all.bgSoundTimer ?? "Off"
                    onChosen: (v) => Preferences.set("bgSoundTimer", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: bgSoundSheet.accepted()
            }
        ]
    }

    Sheet {
        id: textSizeSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Text Size")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Preferred reading size")
                PopUpButton {
                    items: [
                        { text: qsTr("Small"), value: "Small" },
                        { text: qsTr("Default"), value: "Default" },
                        { text: qsTr("Large"), value: "Large" },
                        { text: qsTr("Extra Large"), value: "Extra Large" },
                    ]
                    current: Preferences.all.textSize ?? "Default"
                    onChosen: (v) => Preferences.set("textSize", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: textSizeSheet.accepted()
            }
        ]
    }

    Sheet {
        id: kbOptionsSheet
        property string heading: qsTr("Keyboard Options")
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: kbOptionsSheet.heading
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Beep when a modifier key is set")
                Switch {
                    checked: Preferences.all.stickyKeysBeep ?? Access.stickyKeysBeep
                    onToggled: {
                        const next = !checked;
                        Preferences.set("stickyKeysBeep", next);
                        Access.stickyKeysBeep = next;
                    }
                }
            }
            FormRow {
                label: qsTr("Display pressed keys on screen")
                Switch {
                    checked: Preferences.all.stickyKeysOverlay ?? true
                    onToggled: Preferences.set("stickyKeysOverlay", !checked)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: kbOptionsSheet.accepted()
            }
        ]
    }

    Sheet {
        id: pointerOptionsSheet
        property string heading: qsTr("Pointer Options")
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: pointerOptionsSheet.heading
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Press Option key five times to toggle Mouse Keys")
                Switch {
                    checked: Preferences.all.mouseKeysOptionToggle ?? false
                    onToggled: Preferences.set("mouseKeysOptionToggle", !checked)
                }
            }
            FormRow {
                label: qsTr("Ignore built-in trackpad when Mouse Keys is on")
                Switch {
                    checked: Preferences.all.mouseKeysIgnoreTrackpad ?? false
                    onToggled: Preferences.set("mouseKeysIgnoreTrackpad", !checked)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: pointerOptionsSheet.accepted()
            }
        ]
    }

    Sheet {
        id: flashTestSheet
        objectName: "a11yFlashTestSheet"
        settings: page.settings
        chromeless: true
        sheetWidth: 450
        onAccepted: close()
        AccessibilityFlashAlertPreviewPane {
            objectName: "a11yFlashAlertPreviewPane"
            onTestFlashClicked: page.triggerScreenFlash()
        }
    }

    Rectangle {
        id: screenFlashOverlay
        objectName: "screenFlashOverlay"
        parent: page.settings.contentItem
        anchors.fill: parent
        z: 500
        color: "#ffffff"
        opacity: 0
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation { duration: Theme.reduceMotion ? 0 : 140 }
        }
    }

    Timer {
        id: screenFlashTimer
        interval: 160
        repeat: false
        onTriggered: screenFlashOverlay.opacity = 0
    }
}
