import QtQuick
import Ambrosia
import Settings

// One of Accessibility's pages (the window's anchor says which): Zoom,
// Display, Motion, Audio, Keyboard or Pointer Control, each with the rows
// of the Mac's page that KWin or KDE's settings act on.
Page {
    id: page

    readonly property string kind: settings.anchor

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
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Modifier key for scroll gesture")
            }
            PopUpButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("⌃ Control"), value: "control" },
                    { text: qsTr("⌥ Option"), value: "option" },
                    { text: qsTr("⌘ Command"), value: "command" },
                ]
                current: Preferences.all.zoomScrollModifier ?? "control"
                onChosen: (v) => Preferences.set("zoomScrollModifier", v)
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
                checked: Preferences.all.invertColors ?? false
                onToggled: Preferences.set("invertColors", !checked)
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
            width: parent.width
            height: 66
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
                onToggled: Access.reduceMotion = !checked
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
            height: 36.5
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Play stereo audio as mono")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.monoAudio ?? false
                onToggled: Preferences.set("monoAudio", !checked)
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
                        + "<br><font color='" + (Look.dark ? "#429cff" : "#007aff") + "'>" + qsTr("Learn more…") + "</font>"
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
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Sticky Keys")
            description: qsTr("Press modifier keys one at a time for a key combination, without holding them.")
            Switch {
                checked: Access.stickyKeys
                onToggled: Access.stickyKeys = !checked
            }
        }
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Slow Keys")
            description: qsTr("A key must be held for a moment before it's taken.")
            Switch {
                checked: Access.slowKeys
                onToggled: Access.slowKeys = !checked
            }
        }
    }
    Box {
        visible: page.kind === "keyboard"
        FormRow {
            label: qsTr("Additional keyboard shortcuts can be set in Keyboard settings.")
            muted: true
            PushButton {
                text: qsTr("Keyboard Settings…")
                onClicked: page.settings.choose("keyboard")
            }
        }
    }

    // Pointer Control
    SectionHeading {
        visible: page.kind === "pointer"
        first: true
        text: qsTr("Alternate Control Methods")
    }
    Box {
        visible: page.kind === "pointer"
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Mouse Keys")
            description: qsTr("Move the pointer with the numeric keypad.")
            Switch {
                checked: Access.mouseKeys
                onToggled: Access.mouseKeys = !checked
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
                    checked: Preferences.all.zoomSmoothImages ?? true
                    onToggled: Preferences.set("zoomSmoothImages", !checked)
                }
            }
            FormRow {
                label: qsTr("Zoom follows keyboard focus")
                Switch {
                    checked: Preferences.all.zoomFollowFocus ?? false
                    onToggled: Preferences.set("zoomFollowFocus", !checked)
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
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Background Sound")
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
                        { text: qsTr("Balanced Noise"), value: "Balanced Noise" },
                        { text: qsTr("Dark Noise"), value: "Dark Noise" },
                    ]
                    current: Preferences.all.bgSoundKind ?? "Rain"
                    onChosen: (v) => Preferences.set("bgSoundKind", v)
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
}
