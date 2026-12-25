import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 470
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool volumeEnabled: false
    property int volumeLevel: 0 // -100..100 in steps of 20 (11 stops)
    property bool eqEnabled: false
    property int eqIndex: 0
    property var eqPresets: ["", "Acoustic", "Bass Booster", "Classical", "Dance", "Deep", "Electronic", "Flat", "Hip Hop", "Jazz", "Latin", "Loudness", "Lounge", "Piano", "Pop", "R&B", "Rock", "Small Speakers", "Spoken Word", "Treble Booster", "Vocal Booster"]
    property bool ratingEnabled: false
    property int rating: 0 // 0..5
    property bool rememberEnabled: false
    property int rememberIndex: 0
    property bool skipShuffleEnabled: false
    property int skipShuffleIndex: 0
    property bool gaplessEnabled: false
    property int gaplessIndex: 0
    property var yesNoOptions: ["No", "Yes"]

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbOffFill: dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTickInk: dark ? "#e3e2e2" : "#212121"
    readonly property color popDisFill: dark ? "#262626" : "#ececec"
    readonly property color popEnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color popDisInk: dark ? "#616060" : "#b8b8b8"
    readonly property color popDisChev: dark ? "#616060" : "#b8b8b8"
    readonly property color popEnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackDisLeft: dark ? "#434343" : "#cecece"
    readonly property color trackEnLeft: dark ? "#515151" : "#bdbdbd"
    readonly property color trackRight: dark ? "#343434" : "#dedede"
    readonly property color tickFill: dark ? "#434141" : "#dcdcdc"
    readonly property color starOffFill: dark ? "#343434" : "#dedede"
    readonly property color starOnFill: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: {
        starsCanvas.requestPaint()
        eqChev.requestPaint()
        remChev.requestPaint()
        skipChev.requestPaint()
        gapChev.requestPaint()
    }
    onRatingChanged: starsCanvas.requestPaint()
    onEqEnabledChanged: eqChev.requestPaint()
    onRememberEnabledChanged: remChev.requestPaint()
    onSkipShuffleEnabledChanged: skipChev.requestPaint()
    onGaplessEnabledChanged: gapChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    component CheckBox14: Rectangle {
        id: cb
        property bool checked: false
        signal toggled()
        width: 14
        height: 14
        radius: 4.5
        color: checked ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: tickCanvas
            anchors.fill: parent
            visible: cb.checked
            onVisibleChanged: if (visible) requestPaint()
            Connections {
                target: root
                function onDarkChanged() { tickCanvas.requestPaint() }
            }
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 7.2)
                ctx.lineTo(6.0, 9.6)
                ctx.lineTo(10.5, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cb.toggled()
        }
    }

    component SmallChev: Canvas {
        property bool active: false
        width: 10
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = active ? root.popEnInk : root.popDisChev
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.4, 4.4)
            ctx.lineTo(5.0, 1.8)
            ctx.lineTo(7.6, 4.4)
            ctx.moveTo(2.4, 7.6)
            ctx.lineTo(5.0, 10.2)
            ctx.lineTo(7.6, 7.6)
            ctx.stroke()
        }
    }

    // Row 1: Volume Adjustment
    Text {
        x: 164 - implicitWidth
        y: 12.5
        text: "Volume Adjustment:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 12
        checked: root.volumeEnabled
        onToggled: root.volumeEnabled = !root.volumeEnabled
    }

    // Volume slider (track x: 190..453, y: 11, h: 4)
    Item {
        id: volSlider
        x: 190
        y: 4
        width: 263
        height: 20

        property real frac: (root.volumeLevel + 100) / 200.0
        property real knobCenterX: 5.0 + frac * 253.0

        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 4
            radius: 2
            color: root.trackRight
        }

        Rectangle {
            x: 0
            y: 7
            width: Math.max(4, Math.min(parent.width, volSlider.knobCenterX))
            height: 4
            radius: 2
            color: root.volumeEnabled ? root.trackEnLeft : root.trackDisLeft
        }

        // 11 tick dots below track
        Repeater {
            model: 11
            Rectangle {
                x: 4.0 + index * 25.3
                y: 14.0
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.tickFill
            }
        }

        // White vertical pill knob (10x17.5, r: 5)
        Rectangle {
            x: volSlider.knobCenterX - 5
            y: 0.25
            width: 10
            height: 17.5
            radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var t = Math.max(0, Math.min(1, (mx - 4.75) / 253.0))
                var step = Math.round(t * 10)
                root.volumeLevel = -100 + step * 20
                root.volumeEnabled = true
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }

    Text {
        x: 190.5
        y: 25.5
        text: "-100%"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 321.5 - implicitWidth / 2
        y: 25.5
        text: "None"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 453.0 - implicitWidth
        y: 25.5
        text: "+100%"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    // Row 2: Equalizer Preset
    Text {
        x: 164 - implicitWidth
        y: 59.5
        text: "Equalizer Preset:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 59
        checked: root.eqEnabled
        onToggled: root.eqEnabled = !root.eqEnabled
    }

    Rectangle {
        x: 189
        y: 56
        width: 265
        height: 20
        radius: 5
        color: root.eqEnabled ? root.popEnFill : root.popDisFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.eqPresets[root.eqIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.eqEnabled ? root.popEnInk : root.popDisInk
            renderType: Text.NativeRendering
        }

        SmallChev {
            id: eqChev
            x: parent.width - 15.5
            y: 4
            active: root.eqEnabled
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.eqEnabled) {
                    root.eqIndex = (root.eqIndex + 1) % root.eqPresets.length
                }
            }
        }
    }

    // Row 3: My Rating
    Text {
        x: 164 - implicitWidth
        y: 82.5
        text: "My Rating:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 82
        checked: root.ratingEnabled
        onToggled: root.ratingEnabled = !root.ratingEnabled
    }

    Canvas {
        id: starsCanvas
        x: 188
        y: 83
        width: 62
        height: 13

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            for (var s = 0; s < 5; s++) {
                var cx = 7.0 + s * 12.0
                var cy = 6.75
                var outerR = 5.6
                var innerR = 2.25
                ctx.beginPath()
                for (var i = 0; i < 10; i++) {
                    var a = -Math.PI / 2 + i * Math.PI / 5
                    var r = (i % 2 === 0) ? outerR : innerR
                    var px = cx + Math.cos(a) * r
                    var py = cy + Math.sin(a) * r
                    if (i === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.closePath()
                ctx.fillStyle = (s < root.rating) ? root.starOnFill : root.starOffFill
                ctx.fill()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(mouse) {
                var clicked = Math.max(1, Math.min(5, Math.floor((mouse.x - 1) / 12) + 1))
                root.rating = (root.rating === clicked) ? 0 : clicked
                root.ratingEnabled = true
            }
        }
    }

    // Row 4: Remember playback position
    Text {
        x: 164 - implicitWidth
        y: 105.5
        text: "Remember playback position:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 105
        checked: root.rememberEnabled
        onToggled: root.rememberEnabled = !root.rememberEnabled
    }

    Rectangle {
        x: 189
        y: 102
        width: 58.5
        height: 20
        radius: 5
        color: root.rememberEnabled ? root.popEnFill : root.popDisFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.yesNoOptions[root.rememberIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.rememberEnabled ? root.popEnInk : root.popDisInk
            renderType: Text.NativeRendering
        }

        SmallChev {
            id: remChev
            x: parent.width - 15.5
            y: 4
            active: root.rememberEnabled
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.rememberEnabled) {
                    root.rememberIndex = (root.rememberIndex + 1) % 2
                }
            }
        }
    }

    // Row 5: Skip when shuffling
    Text {
        x: 164 - implicitWidth
        y: 130.5
        text: "Skip when shuffling:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 130
        checked: root.skipShuffleEnabled
        onToggled: root.skipShuffleEnabled = !root.skipShuffleEnabled
    }

    Rectangle {
        x: 189
        y: 127
        width: 58.5
        height: 20
        radius: 5
        color: root.skipShuffleEnabled ? root.popEnFill : root.popDisFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.yesNoOptions[root.skipShuffleIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.skipShuffleEnabled ? root.popEnInk : root.popDisInk
            renderType: Text.NativeRendering
        }

        SmallChev {
            id: skipChev
            x: parent.width - 15.5
            y: 4
            active: root.skipShuffleEnabled
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.skipShuffleEnabled) {
                    root.skipShuffleIndex = (root.skipShuffleIndex + 1) % 2
                }
            }
        }
    }

    // Row 6: Part of a gapless album
    Text {
        x: 164 - implicitWidth
        y: 155.5
        text: "Part of a gapless album:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    CheckBox14 {
        x: 172
        y: 155
        checked: root.gaplessEnabled
        onToggled: root.gaplessEnabled = !root.gaplessEnabled
    }

    Rectangle {
        x: 189
        y: 152
        width: 58.5
        height: 20
        radius: 5
        color: root.gaplessEnabled ? root.popEnFill : root.popDisFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.yesNoOptions[root.gaplessIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.gaplessEnabled ? root.popEnInk : root.popDisInk
            renderType: Text.NativeRendering
        }

        SmallChev {
            id: gapChev
            x: parent.width - 15.5
            y: 4
            active: root.gaplessEnabled
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.gaplessEnabled) {
                    root.gaplessIndex = (root.gaplessIndex + 1) % 2
                }
            }
        }
    }
}
