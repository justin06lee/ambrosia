// SpokenContentPrefsPane.qml — macOS 27.3 Accessibility Spoken Content preferences pane
// Nib: AccessibilitySettingsExtension.appex/UAPSpokenContentViewController (432x350)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 432
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#dedddd" : "#272727"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbChkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color trackBg: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color tickCol: dark ? "#5a5959" : "#bdbdbd"
    readonly property color iconInk: dark ? "#a8a8a8" : "#808080"
    readonly property color divCol: dark ? "#3f3d3d" : "#e5e5e5"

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
                property color strokeColor: root.cbChkInk
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = strokeColor
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: sc.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

    // Row 1: System Voice popup + Play
    Text {
        x: 18; y: 20; width: 92; height: 16
        text: "System Voice:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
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
            renderType: Text.NativeRendering
        }
        Canvas {
            id: voiceChev
            x: parent.width - 18; y: 4; width: 12; height: 16
            property color strokeColor: root.btnInk
            onStrokeColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = strokeColor
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2)
                ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.voicePickerClicked() }
    }
    Rectangle {
        x: 332; y: 16; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Play"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.playClicked() }
    }

    // Row 2: Speaking Rate slider + tortoise/hare glyphs
    Text {
        x: 18; y: 59; width: 92; height: 16
        text: "Speaking Rate:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Canvas {
        id: tortoiseIc
        x: 119; y: 61.5; width: 24; height: 13
        property color fillCol: root.iconInk
        onFillColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = fillCol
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
                color: root.tickCol
            }
        }
        Rectangle {
            x: Math.round(root.speakingRate * (174 - 19))
            y: 0.5; width: 19; height: 15; radius: 7.5
            color: "#ffffff"
            border.color: root.dark ? "transparent" : "#dcdcdc"
            border.width: root.dark ? 0 : 0.5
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
        property color fillCol: root.iconInk
        onFillColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = fillCol
            // Body
            ctx.beginPath()
            ctx.ellipse(3, 7, 13, 6.5); ctx.fill()
            // Head
            ctx.beginPath()
            ctx.arc(16.5, 7.5, 3.0, 0, Math.PI * 2); ctx.fill()
            // Ears
            ctx.strokeStyle = fillCol; ctx.lineWidth = 1.8; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(14.5, 5.5); ctx.lineTo(10.5, 2.0)
            ctx.moveTo(16.0, 5.2); ctx.lineTo(13.0, 1.5)
            ctx.stroke()
        }
    }

    // Row 3: Volume slider + speaker glyphs
    Text {
        x: 18; y: 83; width: 92; height: 16
        text: "Volume:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Canvas {
        id: volMinIc
        x: 124; y: 84; width: 14; height: 14
        property color fillCol: root.iconInk
        onFillColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = fillCol
            ctx.beginPath()
            ctx.moveTo(2.5, 5.0); ctx.lineTo(5.5, 5.0); ctx.lineTo(9.5, 1.8)
            ctx.lineTo(9.5, 12.2); ctx.lineTo(5.5, 9.0); ctx.lineTo(2.5, 9.0)
            ctx.closePath(); ctx.fill()
        }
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
                color: root.tickCol
            }
        }
        Rectangle {
            x: Math.round(root.volume * (174 - 19))
            y: 0.5; width: 19; height: 15; radius: 7.5
            color: "#ffffff"
            border.color: root.dark ? "transparent" : "#dcdcdc"
            border.width: root.dark ? 0 : 0.5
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
        property color fillCol: root.iconInk
        onFillColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = fillCol
            ctx.beginPath()
            ctx.moveTo(1.5, 5.2); ctx.lineTo(4.5, 5.2); ctx.lineTo(8.5, 2.0)
            ctx.lineTo(8.5, 13.0); ctx.lineTo(4.5, 9.8); ctx.lineTo(1.5, 9.8)
            ctx.closePath(); ctx.fill()
            ctx.strokeStyle = fillCol; ctx.lineWidth = 1.25; ctx.lineCap = "round"
            var radii = [3.2, 5.8, 8.4]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(9.8, 7.5, radii[i], -0.65, 0.65)
                ctx.stroke()
            }
        }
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
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnInk; renderType: Text.NativeRendering }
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
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnInk; renderType: Text.NativeRendering }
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
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnInk; renderType: Text.NativeRendering }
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
        Text { anchors.centerIn: parent; text: "Options…"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnInk; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.optionsClicked("typing") }
    }
}
