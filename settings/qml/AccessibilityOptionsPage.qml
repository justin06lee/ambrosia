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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: zoomKeySwitch.left
                anchors.rightMargin: 12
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
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                checked: Access.zoom
                onToggled: Access.zoom = !checked
            }
        }
        Item {
            objectName: "a11yZoomTrackpadRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: trackpadZoomUnavailable.left
                anchors.rightMargin: 12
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
            Label {
                id: trackpadZoomUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "a11yZoomScrollRow"
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Use scroll gesture with modifier keys to zoom")
            }
            Switch {
                objectName: "a11yZoomScrollSwitch"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.scrollZoom
                onToggled: Access.scrollZoom = !checked
            }
        }
        Item {
            objectName: "a11yZoomScrollModRow"
            width: parent.width
            height: 43
            enabled: Access.scrollZoom
            opacity: Access.scrollZoom ? 1 : 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                readonly property string currentVal: Access.scrollZoomModifier || "control"
                readonly property string currentText: {
                    for (let i = 0; i < modItems.length; i++)
                        if (modItems[i].value === currentVal)
                            return modItems[i].text;
                    return modItems[0].text;
                }
                anchors.right: parent.right
                anchors.rightMargin: 9.5
                y: 8
                width: 152
                height: 24
                radius: 6
                activeFocusOnTab: true
                Accessible.role: Accessible.ComboBox
                Accessible.name: qsTr("Modifier key for scroll gesture: ") + zoomModCombo.currentText
                Keys.onSpacePressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                Keys.onDownPressed: (event) => { zoomModMenu.openUnder(zoomModCombo); event.accepted = true; }
                color: Look.dark ? "#1a1919" : "#fefefe"
                border.width: zoomModCombo.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
                border.color: zoomModCombo.activeFocus ? Look.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#3a3938" : "#e7e7e7"))
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: zoomModArrow.left
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: zoomModCombo.currentText
                }
                Rectangle {
                    id: zoomModArrow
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
                    onChosen: (v) => Access.scrollZoomModifier = v
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Invert colors")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.invertColors
                onToggled: Access.invertColors = !checked
            }
        }
        Item {
            objectName: "a11yInvertModeRow"
            width: parent.width
            height: 36.5
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Invert colors mode")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Classic only")
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Increase contrast")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.increaseContrast ?? false
                onToggled: Preferences.set("increaseContrast", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reduce transparency")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.reduceTransparency ?? false
                onToggled: Preferences.set("reduceTransparency", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show borders")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.showBorders ?? false
                onToggled: Preferences.set("showBorders", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Differentiate without color")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.differentiateWithoutColor ?? false
                onToggled: Preferences.set("differentiateWithoutColor", !checked)
            }
        }
        Item {
            objectName: "a11yDimFlashingRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: dimFlashUnavailable.left
                anchors.rightMargin: 14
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
            Label {
                id: dimFlashUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show window title icons")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.showWindowTitleIcons ?? false
                onToggled: Preferences.set("showWindowTitleIcons", !checked)
            }
        }
        Item {
            objectName: "a11yDisplayContrastRow"
            width: parent.width
            height: 37
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Display contrast")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
            objectName: "a11yTextSizeRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: textSizeRight.left
                anchors.rightMargin: 14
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
            Label {
                id: textSizeRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: menuSizeRadios.left
                anchors.rightMargin: 12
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Reduce motion")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
            objectName: "a11yAutoPlayRow"
            width: parent.width
            height: 36
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Auto-play animated images")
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
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Prefer non-blinking cursor")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Flash the screen when an alert sound occurs")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.flashScreen
                onToggled: Access.flashScreen = !checked
            }
        }
        Item {
            width: parent.width
            height: 38
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Play stereo audio as mono")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Access.monoAudio
                onToggled: Access.monoAudio = !checked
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: bgSoundSwitch.left
                anchors.rightMargin: 14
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
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                checked: Preferences.all.bgSoundsEnabled ?? false
                onToggled: Preferences.set("bgSoundsEnabled", !checked)
            }
        }
        Item {
            width: parent.width
            height: 40
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Background sounds volume")
            }
            Slider {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: bgIdleSwitch.left
                anchors.rightMargin: 14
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
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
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
            objectName: "a11yHeadphoneAccommRow"
            width: parent.width
            height: 54
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: hpAccommUnavailable.left
                anchors.rightMargin: 14
                spacing: 2
                Label { text: qsTr("Headphone Accommodations") }
                Label {
                    width: parent.width
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Customize audio for supported headphones.")
                }
            }
            Label {
                id: hpAccommUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
            objectName: "a11yFullKeyboardRow"
            width: parent.width
            height: 183
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: fkaRight.left
                anchors.rightMargin: 14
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
            Label {
                id: fkaRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 48
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: kbSettingsBtn.left
                anchors.rightMargin: 14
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: stickyRight.left
                anchors.rightMargin: 14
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: slowRight.left
                anchors.rightMargin: 14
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
            objectName: "a11yKeyboardRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: a11yKbRight.left
                anchors.rightMargin: 14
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
            Label {
                id: a11yKbRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "a11yPanelEditorRow"
            width: parent.width
            height: 48
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: panelEditorBtn.left
                anchors.rightMargin: 14
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("The Panel Editor allows you to customize the panels shown by Accessibility Keyboard.")
            }
            Label {
                id: panelEditorBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Double-click speed")
            }
            Slider {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                value: Access.doubleClickSpeed
                onMoved: (v) => Access.doubleClickSpeed = v
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spring-loading")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.springLoading ?? true
                onToggled: Preferences.set("springLoading", !checked)
            }
        }
        Item {
            width: parent.width
            height: 39
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Spring-loading speed")
            }
            Slider {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: mouseKeysRight.left
                anchors.rightMargin: 14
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
                    objectName: "mouseKeysInfoBtn"
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: {
                        mouseKeysDialog.initialDelay = Access.mouseKeysInitialDelay;
                        mouseKeysDialog.maximumSpeed = Access.mouseKeysMaxSpeed;
                        mouseKeysSheet.open = true;
                    }
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: altPtrRight.left
                anchors.rightMargin: 14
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
            Label {
                id: altPtrRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: headPtrRight.left
                anchors.rightMargin: 14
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
            Label {
                id: headPtrRight
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
                    checked: Access.zoomSmoothImages
                    onToggled: Access.zoomSmoothImages = !checked
                }
            }
            FormRow {
                label: qsTr("Zoom follows keyboard focus")
                Switch {
                    checked: Access.zoomFollowFocus
                    onToggled: Access.zoomFollowFocus = !checked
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
                    checked: Access.stickyKeysBeep
                    onToggled: Access.stickyKeysBeep = !checked
                }
            }
            FormRow {
                objectName: "a11yStickyOverlayRow"
                enabled: false
                opacity: 0.55
                label: qsTr("Display pressed keys on screen")
                Label {
                    color: Theme.color.label.secondary
                    text: qsTr("Not available")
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
        id: mouseKeysSheet
        objectName: "mouseKeysSheetHost"
        settings: page.settings
        chromeless: true
        sheetWidth: 416
        onAccepted: mouseKeysDialog.accepted()
        MouseKeysOptionsSheet {
            id: mouseKeysDialog
            objectName: "mouseKeysDialog"
            hostedInSheet: true
            dark: Look.dark
            // kaccessrc backs Initial Delay (MKDelay) and Maximum Speed (MKMaxSpeed),
            // but has no Option×5 shortcut or built-in trackpad inhibit toggle.
            optionFiveTimesEnabled: false
            ignoreTrackpadEnabled: false
            optionFiveTimes: false
            ignoreBuiltInTrackpad: false
            onCancelled: mouseKeysSheet.close()
            onAccepted: {
                Access.mouseKeysInitialDelay = initialDelay;
                Access.mouseKeysMaxSpeed = maximumSpeed;
                mouseKeysSheet.close();
            }
        }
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
