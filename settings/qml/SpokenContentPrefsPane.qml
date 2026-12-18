// SpokenContentPrefsPane.qml — macOS 26 Accessibility Spoken Content preferences pane
// Nib: AccessibilitySettingsExtension.appex/UAPSpokenContentViewController-view-432x350 (432x350)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 432
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string selectedVoice: "Loading Voices…"
    property real speakingRate: 0.5
    property real volume: 1.0
    property bool speakAnnouncements: false
    property bool speakSelection: false
    property bool speakUnderPointer: false
    property bool speakTypingFeedback: true

    signal playClicked()
    signal voicePickerClicked()
    signal optionsClicked(string feature)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbChkInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color trackBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackFill: Theme.dark ? "#515151" : "#bfbfbf"
    readonly property color iconInk: Theme.dark ? "#9a9a9a" : "#7b7b7b"
    readonly property color divCol: Theme.dark ? "#393939" : "#dddddd"

    component SpokenCheck: Item {
        id: sc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: sc.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: scCv
                anchors.fill: parent
                visible: sc.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.cbChkInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { scCv.requestPaint() } }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: sc.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

    // Row 1: System Voice popup + Play
    Text {
        x: 18; y: 20; width: 95; height: 16
        text: "System Voice:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 119; y: 16; width: 205; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; height: 24
            text: root.selectedVoice
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: voiceChev
            x: parent.width - 18; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2)
                ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { voiceChev.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.voicePickerClicked() }
    }
    Rectangle {
        x: 332; y: 16; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Play"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.playClicked() }
    }

    // Row 2: Speaking Rate slider + tortoise/hare glyphs
    Text {
        x: 18; y: 59; width: 95; height: 16
        text: "Speaking Rate:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Canvas {
        id: tortoiseIc
        x: 119; y: 61.5; width: 24; height: 13
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = root.iconInk
            // Shell
            ctx.beginPath()
            ctx.arc(10.5, 8.5, 6.5, Math.PI, 0)
            ctx.closePath(); ctx.fill()
            // Head
            ctx.beginPath()
            ctx.arc(19.0, 6.5, 2.5, 0, Math.PI * 2); ctx.fill()
            // Legs
            ctx.fillRect(4.5, 9.0, 2.5, 3.0)
            ctx.fillRect(14.0, 9.0, 2.5, 3.0)
        }
        Connections { target: Theme; function onDarkChanged() { tortoiseIc.requestPaint() } }
    }
    Item {
        x: 150; y: 58; width: 174; height: 18
        Rectangle {
            x: 0; y: 5; width: 174; height: 6; radius: 3
            color: root.trackBg
            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.round(9.5 + root.speakingRate * (174 - 19)))
                height: 6; radius: 3
                color: root.trackFill
            }
        }
        // 5 tick marks below track
        Repeater {
            model: 5
            Rectangle {
                x: Math.round(9.5 + index * (155 / 4)) - 0.5
                y: 14.5; width: 1; height: 2; radius: 0.5
                color: root.trackFill
            }
        }
        Rectangle {
            x: Math.round(root.speakingRate * (174 - 19))
            y: 0.5; width: 19; height: 15; radius: 7.5
            color: "#ffffff"
            border.color: Theme.dark ? "transparent" : "#d4d4d4"
            border.width: Theme.dark ? 0 : 0.5
        }
        MouseArea {
            anchors.fill: parent
            onPressed: function(e) { root.speakingRate = Math.max(0, Math.min(1, (e.x - 9.5) / 155)) }
            onPositionChanged: function(e) { if (pressed) root.speakingRate = Math.max(0, Math.min(1, (e.x - 9.5) / 155)) }
        }
    }
    Canvas {
        id: hareIc
        x: 332; y: 59; width: 23; height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = root.iconInk
            // Body
            ctx.beginPath()
            ctx.ellipse(3, 7, 13, 6.5, 0, 0, Math.PI * 2); ctx.fill()
            // Head
            ctx.beginPath()
            ctx.arc(16.5, 7.5, 3.0, 0, Math.PI * 2); ctx.fill()
            // Ears
            ctx.strokeStyle = root.iconInk; ctx.lineWidth = 1.8; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(14.5, 5.5); ctx.lineTo(10.5, 2.0)
            ctx.moveTo(16.0, 5.2); ctx.lineTo(13.0, 1.5)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { hareIc.requestPaint() } }
    }

    // Row 3: Volume slider + speaker glyphs
    Text {
        x: 18; y: 83; width: 95; height: 16
        text: "Volume:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Canvas {
        id: volMinIc
        x: 124; y: 84; width: 14; height: 14
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = root.iconInk
            ctx.beginPath()
            ctx.moveTo(2.5, 5.0); ctx.lineTo(5.5, 5.0); ctx.lineTo(9.5, 1.8)
            ctx.lineTo(9.5, 12.2); ctx.lineTo(5.5, 9.0); ctx.lineTo(2.5, 9.0)
            ctx.closePath(); ctx.fill()
        }
        Connections { target: Theme; function onDarkChanged() { volMinIc.requestPaint() } }
    }
    Item {
        x: 150; y: 82; width: 174; height: 18
        Rectangle {
            x: 0; y: 5; width: 174; height: 6; radius: 3
            color: root.trackBg
            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.round(9.5 + root.volume * (174 - 19)))
                height: 6; radius: 3
                color: root.trackFill
            }
        }
        Repeater {
            model: 5
            Rectangle {
                x: Math.round(9.5 + index * (155 / 4)) - 0.5
                y: 14.5; width: 1; height: 2; radius: 0.5
                color: root.trackFill
            }
        }
        Rectangle {
            x: Math.round(root.volume * (174 - 19))
            y: 0.5; width: 19; height: 15; radius: 7.5
            color: "#ffffff"
            border.color: Theme.dark ? "transparent" : "#d4d4d4"
            border.width: Theme.dark ? 0 : 0.5
        }
        MouseArea {
            anchors.fill: parent
            onPressed: function(e) { root.volume = Math.max(0, Math.min(1, (e.x - 9.5) / 155)) }
            onPositionChanged: function(e) { if (pressed) root.volume = Math.max(0, Math.min(1, (e.x - 9.5) / 155)) }
        }
    }
    Canvas {
        id: volMaxIc
        x: 332; y: 83.5; width: 22; height: 15
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = root.iconInk
            ctx.beginPath()
            ctx.moveTo(1.5, 5.2); ctx.lineTo(4.5, 5.2); ctx.lineTo(8.5, 2.0)
            ctx.lineTo(8.5, 13.0); ctx.lineTo(4.5, 9.8); ctx.lineTo(1.5, 9.8)
            ctx.closePath(); ctx.fill()
            ctx.strokeStyle = root.iconInk; ctx.lineWidth = 1.25; ctx.lineCap = "round"
            var radii = [3.2, 5.8, 8.4]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(9.8, 7.5, radii[i], -0.65, 0.65)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { volMaxIc.requestPaint() } }
    }

    // Horizontal hairline separator
    Rectangle {
        x: 12; y: 128.5; width: 408; height: 1
        color: root.divCol
    }

    // 4 feature checkboxes + Options buttons
    SpokenCheck {
        x: 20; y: 148; width: 280
        label: "Speak announcements"
        checked: root.speakAnnouncements
        onToggled: root.speakAnnouncements = !root.speakAnnouncements
    }
    Rectangle {
        x: 330; y: 144; width: 82; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked("announcements") }
    }

    SpokenCheck {
        x: 20; y: 184; width: 280
        label: "Speak selection"
        checked: root.speakSelection
        onToggled: root.speakSelection = !root.speakSelection
    }
    Rectangle {
        x: 330; y: 180; width: 82; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked("selection") }
    }

    SpokenCheck {
        x: 20; y: 220; width: 280
        label: "Speak items under the pointer"
        checked: root.speakUnderPointer
        onToggled: root.speakUnderPointer = !root.speakUnderPointer
    }
    Rectangle {
        x: 330; y: 216; width: 82; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked("pointer") }
    }

    SpokenCheck {
        x: 20; y: 255; width: 280
        label: "Speak typing feedback"
        checked: root.speakTypingFeedback
        onToggled: root.speakTypingFeedback = !root.speakTypingFeedback
    }
    Rectangle {
        x: 330; y: 252; width: 82; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked("typing") }
    }
}
