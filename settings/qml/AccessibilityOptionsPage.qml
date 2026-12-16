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
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Use keyboard shortcuts to zoom")
            description: Access.zoomInKeys !== "" && Access.zoomOutKeys !== ""
                ? qsTr("Zoom in: %1\nZoom out: %2").arg(Access.zoomInKeys).arg(Access.zoomOutKeys) : ""
            Switch {
                checked: Access.zoom
                onToggled: Access.zoom = !checked
            }
        }
        FormRow {
            visible: Access.zoom && Access.scrollZoomKeys !== ""
            label: qsTr("Use scroll gesture with modifier keys to zoom")
            value: Access.scrollZoomKeys
        }
        FormRow {
            label: qsTr("Zoom style")
            PopUpButton {
                enabled: Access.zoom
                items: [
                    { text: qsTr("Full Screen"), value: "full" },
                    { text: qsTr("Picture-in-Picture"), value: "lens" },
                ]
                current: Access.zoomStyle
                onChosen: (value) => Access.zoomStyle = value
            }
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
        FormRow {
            label: qsTr("Reduce motion")
            Switch {
                checked: Access.reduceMotion
                onToggled: Access.reduceMotion = !checked
            }
        }
        FormRow {
            label: qsTr("Prefer non-blinking cursor")
            Switch {
                checked: Access.steadyCursor
                onToggled: Access.steadyCursor = !checked
            }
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
}
