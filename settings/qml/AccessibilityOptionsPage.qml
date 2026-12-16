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
        FormRow {
            label: qsTr("Flash the screen when an alert sound occurs")
            Switch {
                checked: Access.flashScreen
                onToggled: Access.flashScreen = !checked
            }
        }
    }
    Box {
        visible: page.kind === "audio"
        FormRow {
            label: qsTr("System volume can be adjusted in Sound settings.")
            muted: true
            PushButton {
                text: qsTr("Sound Settings…")
                onClicked: page.settings.choose("sound")
            }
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
}
