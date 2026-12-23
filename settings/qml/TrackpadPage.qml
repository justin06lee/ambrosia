import QtQuick
import Ambrosia
import Settings

// Trackpad, as macOS 26 System Settings lays it out: three tabs
// (Point & Click, Scroll & Zoom, More Gestures), an animated gesture
// visualizer card at the top showing the active or hovered gesture on a
// miniature desktop + trackpad, and the live KWin touchpad settings below.
Page {
    id: page

    property string tab: "point"
    property string previewGesture: "tap"

    function defaultGestureFor(t) {
        if (t === "scroll") return "scroll";
        if (t === "gestures") return "mission";
        return "tap";
    }
    onTabChanged: previewGesture = defaultGestureFor(tab)

    Component.onCompleted: Trackpad.read()

    // Top 3-tab segmented switcher (Point & Click | Scroll & Zoom | More Gestures)
    Box {
        Item {
            width: parent.width
            height: Look.boxPadding + Look.segmented + Look.boxPadding
            Segmented {
                x: Look.boxPadding
                y: Look.boxPadding
                items: [
                    { text: qsTr("Point & Click"), value: "point" },
                    { text: qsTr("Scroll & Zoom"), value: "scroll" },
                    { text: qsTr("More Gestures"), value: "gestures" },
                ]
                current: page.tab
                onChosen: (value) => page.tab = value
            }
        }

        // Animated macOS Trackpad Gesture Visualizer Card
        Item {
            id: stage
            width: parent.width
            height: 152

            property real phase: 0
            SequentialAnimation on phase {
                running: page.visible && !(Preferences.all.reduceMotion ?? false)
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 1; duration: 1100; easing.type: Easing.InOutCubic }
                PauseAnimation { duration: 420 }
                NumberAnimation { from: 1; to: 0; duration: 900; easing.type: Easing.InOutCubic }
                PauseAnimation { duration: 380 }
            }

            Rectangle {
                anchors { fill: parent; leftMargin: Look.boxPadding; rightMargin: Look.boxPadding; bottomMargin: Look.boxPadding }
                radius: 10
                color: Look.dark ? "#1b1c1f" : "#f2f3f6"
                border.width: 0.5
                border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.08)
                clip: true

                Row {
                    anchors.centerIn: parent
                    spacing: 28

                    // Left: Miniature desktop screen reacting to the gesture
                    Rectangle {
                        id: miniScreen
                        width: 148
                        height: 94
                        radius: 8
                        anchors.verticalCenter: parent.verticalCenter
                        color: Look.dark ? "#22344c" : "#6c97c7"
                        border.width: 1
                        border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)
                        clip: true

                        // Menu bar (matching miniScreen top corner curvature)
                        Rectangle {
                            width: parent.width; height: 10
                            topLeftRadius: 7; topRightRadius: 7
                            color: Look.dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(1, 1, 1, 0.45)
                        }

                        // Mini app windows reacting to gesture
                        Rectangle {
                            id: winA
                            width: (page.previewGesture === "mission" || page.previewGesture === "app") ? 48 : 88
                            height: (page.previewGesture === "mission" || page.previewGesture === "app") ? 32 : 56
                            radius: 5
                            x: page.previewGesture === "spaces"
                                ? 30 - stage.phase * 110
                                : (page.previewGesture === "mission" || page.previewGesture === "app")
                                    ? 30 - stage.phase * 16
                                    : page.previewGesture === "desktop"
                                        ? 30 - stage.phase * 52
                                        : 30
                            y: page.previewGesture === "mission"
                                ? 22 + stage.phase * 6
                                : page.previewGesture === "app"
                                    ? 28 + stage.phase * 8
                                    : page.previewGesture === "desktop"
                                        ? 22 - stage.phase * 28
                                        : 22
                            color: Look.dark ? "#2a2b2f" : "#ffffff"
                            border.width: 0.5
                            border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.2) : Qt.rgba(0, 0, 0, 0.14)
                            clip: true

                            // Traffic lights
                            Row {
                                x: 5; y: 4; spacing: 3
                                Rectangle { width: 4; height: 4; radius: 2; color: "#ff5f57" }
                                Rectangle { width: 4; height: 4; radius: 2; color: "#febc2e" }
                                Rectangle { width: 4; height: 4; radius: 2; color: "#28c840" }
                            }
                            // Scrollable lines inside window
                            Column {
                                x: 8
                                y: 14 + (page.previewGesture === "scroll"
                                    ? (Trackpad.naturalScroll ? -stage.phase * 18 : stage.phase * 18 - 14)
                                    : 0)
                                spacing: 5
                                Repeater {
                                    model: 6
                                    Rectangle {
                                        required property int index
                                        width: index % 2 === 0 ? 64 : 46
                                        height: 4; radius: 2
                                        color: Look.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16)
                                    }
                                }
                            }
                            // Context menu popup for secondary click
                            Rectangle {
                                visible: page.previewGesture === "secondary"
                                opacity: stage.phase > 0.35 ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 150 } }
                                x: 40; y: 18; width: 38; height: 28; radius: 4
                                color: Look.dark ? "#3b3c40" : "#f7f7f9"
                                border.width: 0.5
                                border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16)
                                Rectangle { x: 4; y: 5; width: 30; height: 6; radius: 2; color: Look.accentBlue }
                                Rectangle { x: 4; y: 15; width: 22; height: 3; radius: 1.5; color: Theme.color.label.tertiary }
                                Rectangle { x: 4; y: 21; width: 26; height: 3; radius: 1.5; color: Theme.color.label.tertiary }
                            }
                        }

                        // Second window for Mission Control / App Exposé / Spaces
                        Rectangle {
                            visible: page.previewGesture === "mission" || page.previewGesture === "app" || page.previewGesture === "spaces"
                            width: (page.previewGesture === "mission" || page.previewGesture === "app") ? 48 : 88
                            height: (page.previewGesture === "mission" || page.previewGesture === "app") ? 32 : 56
                            radius: 5
                            x: page.previewGesture === "spaces"
                                ? 140 - stage.phase * 110
                                : 82 + stage.phase * 6
                            y: (page.previewGesture === "mission" || page.previewGesture === "app") ? 34 : 22
                            color: Look.dark ? "#353942" : "#eef4ff"
                            border.width: 0.5
                            border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.2) : Qt.rgba(0, 0, 0, 0.14)
                        }

                        // Spotlight Search capsule for four-finger pinch
                        Rectangle {
                            visible: page.previewGesture === "search"
                            anchors.centerIn: parent
                            width: 82
                            height: 18
                            radius: 9
                            scale: 0.72 + stage.phase * 0.28
                            opacity: 0.2 + stage.phase * 0.8
                            color: Look.dark ? Qt.rgba(0.16, 0.16, 0.18, 0.92) : Qt.rgba(1, 1, 1, 0.92)
                            border.width: 0.5
                            border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.16)
                            Rectangle {
                                x: 8; anchors.verticalCenter: parent.verticalCenter
                                width: 6; height: 6; radius: 3
                                color: "transparent"; border.width: 1.2; border.color: Look.accentBlue
                            }
                            Rectangle {
                                x: 18; anchors.verticalCenter: parent.verticalCenter
                                width: 38; height: 3; radius: 1.5
                                color: Theme.color.label.tertiary
                            }
                        }

                        // Tap ripple indicator for Tap to Click
                        Rectangle {
                            visible: page.previewGesture === "tap"
                            anchors.centerIn: winA
                            width: 12 + stage.phase * 16
                            height: width
                            radius: width / 2
                            color: "transparent"
                            border.width: 1.5
                            border.color: Look.accentBlue
                            opacity: Math.max(0, 1 - stage.phase)
                        }
                    }

                    // Right: Miniature aluminum Trackpad with animated finger dots
                    Rectangle {
                        id: pad
                        width: 126
                        height: 94
                        radius: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: Look.dark ? "#2c2d31" : "#e3e5ea"
                        border.width: 1
                        border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)

                        readonly property int fingers: page.previewGesture === "tap" ? 1
                            : (page.previewGesture === "secondary" || page.previewGesture === "scroll") ? 2
                            : (page.previewGesture === "desktop" || page.previewGesture === "search") ? 4
                            : (page.previewGesture === "mission" && Trackpad.missionControlGesture === "four") ? 4
                            : (page.previewGesture === "app" && Trackpad.appExposeGesture === "four") ? 4
                            : 3

                        Repeater {
                            model: pad.fingers
                            Rectangle {
                                required property int index
                                readonly property real spread: (index - (pad.fingers - 1) / 2)
                                width: 14
                                height: 14
                                radius: 7
                                color: Look.accentBlue
                                opacity: (page.previewGesture === "tap" || page.previewGesture === "secondary")
                                    ? (0.45 + 0.55 * Math.sin(stage.phase * Math.PI))
                                    : 0.88
                                border.width: 1.5
                                border.color: "#ffffff"
                                x: pad.width / 2 - width / 2
                                    + spread * (page.previewGesture === "desktop" ? (14 + stage.phase * 10)
                                        : page.previewGesture === "search" ? (24 - stage.phase * 12) : 18)
                                    + (page.previewGesture === "spaces" ? (stage.phase - 0.5) * 34 : 0)
                                y: pad.height / 2 - height / 2
                                    + (page.previewGesture === "scroll" ? (0.5 - stage.phase) * 28 : 0)
                                    + (page.previewGesture === "mission" ? (0.5 - stage.phase) * 30 : 0)
                                    + (page.previewGesture === "app" ? (stage.phase - 0.5) * 30 : 0)
                                    + (page.previewGesture === "desktop" ? (index === 0 ? stage.phase * 14 : -stage.phase * 14) : 0)
                                    + (page.previewGesture === "search" ? (index === 0 ? (1 - stage.phase) * 14 : -(1 - stage.phase) * 14) : 0)
                            }
                        }

                        Label {
                            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 7 }
                            text: page.previewGesture === "tap" ? qsTr("One-finger tap")
                                : page.previewGesture === "secondary" ? qsTr("Two-finger click")
                                : page.previewGesture === "scroll" ? qsTr("Two-finger scroll")
                                : page.previewGesture === "spaces" ? qsTr("Three-finger swipe")
                                : page.previewGesture === "desktop" ? qsTr("Four-finger spread")
                                : page.previewGesture === "search" ? qsTr("Four-finger pinch")
                                : page.previewGesture === "app" ? (Trackpad.appExposeGesture === "four" ? qsTr("Four-finger swipe down") : qsTr("Three-finger swipe down"))
                                : (Trackpad.missionControlGesture === "four" ? qsTr("Four-finger swipe up") : qsTr("Three-finger swipe up"))
                            style: Theme.text.caption
                            color: Theme.color.label.secondary
                        }
                    }
                }
            }
        }
    }

    // Tab 1: Point & Click
    Box {
        visible: page.tab === "point"
        FormRow {
            firstLine: Look.sliderKnobHeight
            label: qsTr("Tracking speed")
            Slider {
                trackWidth: 200
                ticks: 10
                captions: [qsTr("Slow"), qsTr("Fast")]
                value: Trackpad.speed
                onMoved: (value) => Trackpad.speed = value
            }
        }
        FormRow {
            visible: Trackpad.twoFingerClick && Trackpad.cornerClick
            label: qsTr("Secondary click")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "secondary" }
            PopUpButton {
                items: [
                    { text: qsTr("Click or Tap with Two Fingers"), value: "twoFingers" },
                    { text: qsTr("Click in Bottom Right Corner"), value: "corner" },
                ]
                current: Trackpad.secondaryClick
                onChosen: (value) => Trackpad.secondaryClick = value
            }
        }
        FormRow {
            visible: Trackpad.canTap
            label: qsTr("Tap to click")
            description: qsTr("Tap with one finger")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "tap" }
            Switch {
                checked: Trackpad.tapToClick
                onToggled: Trackpad.tapToClick = !checked
            }
        }
    }

    // Tab 2: Scroll & Zoom
    Box {
        visible: page.tab === "scroll"
        FormRow {
            label: qsTr("Natural scrolling")
            description: qsTr("Content tracks finger movement")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "scroll" }
            Switch {
                checked: Trackpad.naturalScroll
                onToggled: Trackpad.naturalScroll = !checked
            }
        }
        FormRow {
            label: qsTr("Zoom in or out")
            description: qsTr("Pinch with two fingers in supported apps")
            Label {
                text: qsTr("Enabled")
                color: Theme.color.label.secondary
            }
        }
    }

    // Tab 3: More Gestures
    Box {
        visible: page.tab === "gestures"
        FormRow {
            label: qsTr("Swipe between full-screen apps")
            description: qsTr("Swipe left or right with three or four fingers")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "spaces" }
            Label {
                text: qsTr("Three or Four Fingers")
                color: Theme.color.label.secondary
            }
        }
        FormRow {
            label: qsTr("Mission Control")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "mission" }
            PopUpButton {
                items: [
                    { text: qsTr("Off"), value: "off" },
                    { text: qsTr("Swipe Up with Three Fingers"), value: "three" },
                    { text: qsTr("Swipe Up with Four Fingers"), value: "four" },
                ]
                current: Trackpad.missionControlGesture
                onChosen: (value) => Trackpad.missionControlGesture = value
            }
        }
        FormRow {
            label: qsTr("App Exposé")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "app" }
            PopUpButton {
                items: [
                    { text: qsTr("Off"), value: "off" },
                    { text: qsTr("Swipe Down with Three Fingers"), value: "three" },
                    { text: qsTr("Swipe Down with Four Fingers"), value: "four" },
                ]
                current: Trackpad.appExposeGesture
                onChosen: (value) => Trackpad.appExposeGesture = value
            }
        }
        FormRow {
            label: qsTr("Search")
            description: qsTr("Pinch with thumb and three fingers")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "search" }
            Switch {
                checked: Trackpad.pinchSearch
                onToggled: Trackpad.pinchSearch = !checked
            }
        }
        FormRow {
            label: qsTr("Show Desktop")
            description: qsTr("Spread with thumb and three fingers")
            HoverHandler { onHoveredChanged: if (hovered) page.previewGesture = "desktop" }
            Switch {
                checked: Trackpad.showDesktopGesture
                onToggled: Trackpad.showDesktopGesture = !checked
            }
        }
    }
}
